"""
api/server.py
-------------
FastAPI backend for the Serum Classifier Flutter app.

Supports two swappable model formats via SERUM_MODEL_PATH (env var):
  1. Multimodal TorchScript (.ptl or .pt), default models/model.ptl:
     image + [sex, log1p(age_months)] -> [bilirubin mg/dL, hemoglobin g/dL]
  2. Single-input classification TorchScript (.ptl or .pt):
     image -> [bilirubin probability, hemoglobin probability]
  3. Unified multimodal dict bundle (.pt), e.g.:
       AG/unified_serum_model.pt
     Input : up to 5 images (224x224) + sex + age_months
     Output: continuous regression values + classification probabilities + fold details

Start from the project root:
    uvicorn api.server:app --reload --host 0.0.0.0 --port 8000

To swap models without changing code:
    set SERUM_MODEL_PATH=results_mobilenet_vs_efficientnet/mobile/mobilenetv3_small_combined.ptl
    uvicorn api.server:app --host 0.0.0.0 --port 8000
"""

from __future__ import annotations

import io
import math
import os
from contextlib import asynccontextmanager
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image

import torch
import torch.nn as nn
from torchvision import models, transforms

from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from starlette.concurrency import run_in_threadpool

# ── Paths & Configurable Model Selection ──────────────────────────────────────
_HERE = os.path.dirname(os.path.abspath(__file__))
_PROJECT_DIR = os.path.dirname(_HERE)

DEFAULT_MODEL_PATH = os.path.join(
    _PROJECT_DIR,
    "models",
    "model.ptl",
)
GATEKEEPER_MODEL_PATH = os.path.join(
    _PROJECT_DIR,
    "models",
    "serum_gatekeeper.ptl",
)


def get_model_path() -> str:
    env_path = os.environ.get("SERUM_MODEL_PATH", "").strip()
    if not env_path:
        return DEFAULT_MODEL_PATH
    if os.path.isabs(env_path):
        return env_path
    return os.path.join(_PROJECT_DIR, env_path)


# ── Model definition for AG/unified_serum_model.pt ────────────────────────────
class MultiViewAttentionNet(nn.Module):
    def __init__(self, in_dim: int, tab_dim: int = 2):
        super().__init__()
        self.proj = nn.Sequential(
            nn.Dropout(0.35),
            nn.Linear(in_dim, 128),
            nn.LayerNorm(128),
            nn.GELU(),
        )
        self.attn = nn.Sequential(
            nn.Linear(128, 32),
            nn.Tanh(),
            nn.Linear(32, 1),
        )
        self.head = nn.Sequential(
            nn.Dropout(0.35),
            nn.Linear(128 + tab_dim, 64),
            nn.LayerNorm(64),
            nn.GELU(),
            nn.Dropout(0.25),
            nn.Linear(64, 1),
        )

    def forward(self, x_views: torch.Tensor, x_tab: torch.Tensor):
        h = self.proj(x_views)
        weights = torch.softmax(self.attn(h), dim=1)
        z = (h * weights).sum(dim=1)
        z = torch.cat([z, x_tab], dim=-1)
        logit = self.head(z).squeeze(-1)
        return logit, weights.squeeze(0).squeeze(-1)


IMG_TRANSFORM_128 = transforms.Compose([
    transforms.Resize((128, 128)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
])

IMG_TRANSFORM_224 = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
])


# ── Classification helpers (low / normal / high) ──────────────────────────────
def _classify_hb_from_value(value_gdl: float) -> str:
    if value_gdl < 8.0:
        return "low"
    if value_gdl <= 15.0:
        return "normal"
    return "high"


def _classify_bilirubin_from_value(value_mgdl: float) -> str:
    if value_mgdl < 0.20:
        return "low"
    if value_mgdl < 0.70:
        return "normal"
    return "high"


# ── Global model cache ────────────────────────────────────────────────────────
_loaded_model: Any = None
_loaded_model_type: str = ""  # "torchscript" | "torchscript_multimodal" | "unified_bundle"
_loaded_model_path: str = ""
_backbone: Optional[nn.Module] = None
_gatekeeper_model: Optional[torch.jit.ScriptModule] = None


def _torchscript_model_type(model: torch.jit.ScriptModule) -> str:
    input_count = len(model.forward.schema.arguments) - 1
    if input_count == 1:
        return "torchscript"
    if input_count == 2:
        return "torchscript_multimodal"
    raise ValueError(
        f"Unsupported TorchScript model input count {input_count}: "
        f"{model.forward.schema}"
    )


def _load_model(force_reload: bool = False):
    global _loaded_model, _loaded_model_type, _loaded_model_path, _backbone

    model_path = get_model_path()
    if not force_reload and _loaded_model is not None and _loaded_model_path == model_path:
        return _loaded_model, _loaded_model_type

    if not os.path.exists(model_path):
        raise FileNotFoundError(f"Model file not found: {model_path}")

    # Try TorchScript / PyTorch Mobile Lite (.ptl or traced .pt) first
    if model_path.endswith(".ptl"):
        model = torch.jit.load(model_path, map_location="cpu")
        model.eval()
        _loaded_model = model
        _loaded_model_type = _torchscript_model_type(model)
        _loaded_model_path = model_path
        return _loaded_model, _loaded_model_type

    # Otherwise inspect .pt: could be TorchScript or dict bundle
    try:
        model = torch.jit.load(model_path, map_location="cpu")
        model.eval()
        _loaded_model = model
        _loaded_model_type = _torchscript_model_type(model)
        _loaded_model_path = model_path
        return _loaded_model, _loaded_model_type
    except RuntimeError:
        bundle = torch.load(model_path, map_location="cpu", weights_only=False)
        if not isinstance(bundle, dict) or "bilirubin_folds" not in bundle:
            raise ValueError(f"Unsupported .pt file format at {model_path}")
        if _backbone is None:
            backbone = models.efficientnet_b0(
                weights=models.EfficientNet_B0_Weights.DEFAULT
            )
            backbone.classifier = nn.Identity()
            backbone.eval()
            _backbone = backbone
        _loaded_model = bundle
        _loaded_model_type = "unified_bundle"
        _loaded_model_path = model_path
        return _loaded_model, _loaded_model_type


def _load_gatekeeper_model() -> torch.jit.ScriptModule:
    global _gatekeeper_model
    if _gatekeeper_model is None:
        if not os.path.exists(GATEKEEPER_MODEL_PATH):
            raise FileNotFoundError(
                f"Serum gatekeeper model not found: {GATEKEEPER_MODEL_PATH}"
            )
        model = torch.jit.load(GATEKEEPER_MODEL_PATH, map_location="cpu")
        model.eval()
        _gatekeeper_model = model
    return _gatekeeper_model


# ── Inference helpers ──────────────────────────────────────────────────────────
def _score_gatekeeper(
    model: torch.jit.ScriptModule, pil_images: List[Image.Image]
) -> float:
    batch = torch.stack([IMG_TRANSFORM_128(img) for img in pil_images])
    with torch.no_grad():
        out = model(batch)
    if out.numel() != len(pil_images):
        raise ValueError(
            "Expected one gatekeeper score per image, "
            f"got output shape {tuple(out.shape)}"
        )
    return float(out.reshape(-1).clamp(0.0, 1.0).max().item())


def _predict_torchscript(
    model: torch.jit.ScriptModule, pil_images: List[Image.Image]
) -> Dict[str, Any]:
    batch = torch.stack([IMG_TRANSFORM_128(img) for img in pil_images])
    with torch.no_grad():
        out = model(batch)  # (N, 2): [bilirubin_prob, hemoglobin_prob]

    probs = out.cpu().numpy()
    bil_probs = probs[:, 0].tolist()
    hb_probs = probs[:, 1].tolist()

    bil_prob = float(np.mean(bil_probs))
    hb_prob = float(np.mean(hb_probs))

    # Binary thresholds from training:
    #   Bilirubin : >= 0.70 mg/dL (12.0 µmol/L) -> high, < 0.70 -> normal
    #   Hemoglobin: >= 8.0 g/dL   (80 g/L)      -> normal, < 8.0 -> low
    bil_class = "high" if bil_prob >= 0.5 else "normal"
    hb_class = "normal" if hb_prob >= 0.5 else "low"

    return {
        "model_name": os.path.basename(_loaded_model_path),
        "model_type": "classification_only",
        "hemoglobin": {
            "value": None,
            "value_si": None,
            "probability": round(hb_prob, 4),
            "classification": hb_class,
            "fold_values": [],
            "fold_probs": [round(float(p), 4) for p in hb_probs],
        },
        "bilirubin": {
            "value": None,
            "value_si": None,
            "probability": round(bil_prob, 4),
            "classification": bil_class,
            "fold_values": [],
            "fold_probs": [round(float(p), 4) for p in bil_probs],
        },
        "attention_weights": [],
        "image_count": len(pil_images),
    }


def _predict_multimodal_torchscript(
    model: torch.jit.ScriptModule,
    pil_images: List[Image.Image],
    sex: int,
    age_months: int,
) -> Dict[str, Any]:
    batch = torch.stack([IMG_TRANSFORM_128(img) for img in pil_images])
    log_age = math.log1p(max(age_months, 0))
    tabular = torch.tensor(
        [[float(sex), log_age]], dtype=torch.float32
    ).repeat(len(pil_images), 1)

    with torch.no_grad():
        out = model(batch, tabular)

    if out.ndim != 2 or out.shape[0] != len(pil_images) or out.shape[1] != 2:
        raise ValueError(
            "Expected multimodal model output with shape "
            f"({len(pil_images)}, 2), got {tuple(out.shape)}"
        )

    predictions = out.cpu().numpy()
    bil_value = max(0.0, float(np.mean(predictions[:, 0])))
    hb_value = max(0.0, float(np.mean(predictions[:, 1])))

    return {
        "model_name": os.path.basename(_loaded_model_path),
        "model_type": "regression_and_classification",
        "hemoglobin": {
            "value": round(hb_value, 4),
            "value_si": round(hb_value * 10, 2),
            "probability": None,
            "classification": _classify_hb_from_value(hb_value),
            "fold_values": [],
            "fold_probs": [],
        },
        "bilirubin": {
            "value": round(bil_value, 4),
            "value_si": round(bil_value * 17.104, 2),
            "probability": None,
            "classification": _classify_bilirubin_from_value(bil_value),
            "fold_values": [],
            "fold_probs": [],
        },
        "attention_weights": [],
        "image_count": len(pil_images),
    }


def _predict_target_bundle(
    feats: np.ndarray,
    tab_raw: np.ndarray,
    clf_folds: list,
    reg_folds: list,
    min_val: float = 0.0,
) -> Tuple[float, List[float], float, List[float], np.ndarray]:
    fold_probs, fold_vals, attn_list = [], [], []

    for ckpt in clf_folds:
        vis_sc = (feats - ckpt["scaler_vis_mean"]) / ckpt["scaler_vis_scale"]
        tab_sc = (tab_raw - ckpt["scaler_tab_mean"]) / ckpt["scaler_tab_scale"]
        x_vis = torch.tensor(vis_sc, dtype=torch.float32).unsqueeze(0)
        x_tab = torch.tensor(tab_sc, dtype=torch.float32).unsqueeze(0)
        m = MultiViewAttentionNet(in_dim=ckpt["in_dim"], tab_dim=ckpt["tab_dim"])
        m.load_state_dict(ckpt["model_state_dict"])
        m.eval()
        with torch.no_grad():
            logit, attn_w = m(x_vis, x_tab)
            prob = float(torch.sigmoid(logit).item())
        fold_probs.append(prob)
        attn_list.append(attn_w.numpy())

    for rckpt in reg_folds:
        vis_sc = (feats - rckpt["scaler_vis_mean"]) / rckpt["scaler_vis_scale"]
        tab_sc = (tab_raw - rckpt["scaler_tab_mean"]) / rckpt["scaler_tab_scale"]
        x_vis = torch.tensor(vis_sc, dtype=torch.float32).unsqueeze(0)
        x_tab = torch.tensor(tab_sc, dtype=torch.float32).unsqueeze(0)
        m = MultiViewAttentionNet(in_dim=rckpt["in_dim"], tab_dim=rckpt["tab_dim"])
        m.load_state_dict(rckpt["model_state_dict"])
        m.eval()
        with torch.no_grad():
            raw_pred, _ = m(x_vis, x_tab)
            val = max(min_val, float(raw_pred.item()) + float(rckpt["y_mean"]))
        fold_vals.append(val)

    mean_prob = float(np.mean(fold_probs))
    mean_val = float(np.mean(fold_vals))
    mean_attn = np.mean(attn_list, axis=0)
    return mean_val, fold_vals, mean_prob, fold_probs, mean_attn


def _predict_bundle(
    bundle: dict, pil_images: List[Image.Image], sex: int, age_months: int
) -> Dict[str, Any]:
    assert _backbone is not None
    batch = torch.stack([IMG_TRANSFORM_224(img) for img in pil_images])
    with torch.no_grad():
        feats = _backbone(batch).numpy().astype(np.float32)

    tab_raw = np.array([float(sex), math.log1p(age_months)], dtype=np.float32)

    hb_val, hb_vals, hb_prob, hb_probs, hb_attn = _predict_target_bundle(
        feats, tab_raw, bundle["hemoglobin_folds"], bundle["hemoglobin_reg_folds"], min_val=0.0
    )
    bil_val, bil_vals, bil_prob, bil_probs, _ = _predict_target_bundle(
        feats, tab_raw, bundle["bilirubin_folds"], bundle["bilirubin_reg_folds"], min_val=0.0
    )

    return {
        "model_name": os.path.basename(_loaded_model_path),
        "model_type": "regression_and_classification",
        "hemoglobin": {
            "value": round(hb_val, 4),
            "value_si": round(hb_val * 10, 2),
            "probability": round(hb_prob, 4),
            "classification": _classify_hb_from_value(hb_val),
            "fold_values": [round(v, 4) for v in hb_vals],
            "fold_probs": [round(p, 4) for p in hb_probs],
        },
        "bilirubin": {
            "value": round(bil_val, 4),
            "value_si": round(bil_val * 17.104, 2),
            "probability": round(bil_prob, 4),
            "classification": _classify_bilirubin_from_value(bil_val),
            "fold_values": [round(v, 4) for v in bil_vals],
            "fold_probs": [round(p, 4) for p in bil_probs],
        },
        "attention_weights": [round(float(w), 4) for w in hb_attn.tolist()],
        "image_count": len(pil_images),
    }


def _run_inference(
    model: Any,
    model_type: str,
    pil_images: List[Image.Image],
    sex: int,
    age_months: int,
) -> Dict[str, Any]:
    if model_type == "torchscript":
        return _predict_torchscript(model, pil_images)
    if model_type == "torchscript_multimodal":
        return _predict_multimodal_torchscript(
            model, pil_images, sex, age_months
        )
    if model_type == "unified_bundle":
        return _predict_bundle(model, pil_images, sex, age_months)
    raise RuntimeError(f"Unsupported loaded model type: {model_type}")


# ── FastAPI App ───────────────────────────────────────────────────────────────
@asynccontextmanager
async def lifespan(app: FastAPI):
    torch.set_num_threads(1)
    _load_model()
    print(f"[Serum API] Loaded {_loaded_model_type} model: {_loaded_model_path}")
    _load_gatekeeper_model()
    print(f"[Serum API] Loaded serum gatekeeper model: {GATEKEEPER_MODEL_PATH}")
    yield


app = FastAPI(title="Serum Classifier API", version="1.1.0", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["POST", "GET"],
    allow_headers=["*"],
)


@app.get("/health")
async def health():
    model_path = get_model_path()
    return {
        "status": "ok",
        "model_name": os.path.basename(model_path),
        "model_path": model_path,
        "model_type": _loaded_model_type,
        "gatekeeper_model": os.path.basename(GATEKEEPER_MODEL_PATH),
    }


@app.post("/check-serum")
async def check_serum(images: List[UploadFile] = File(...)):
    if not images:
        raise HTTPException(status_code=400, detail="At least one image is required.")
    if len(images) > 2:
        raise HTTPException(
            status_code=400,
            detail="At most two images can be checked (selected and original).",
        )

    pil_images = []
    for image in images:
        data = await image.read()
        try:
            pil_images.append(Image.open(io.BytesIO(data)).convert("RGB"))
        except (OSError, ValueError) as exc:
            raise HTTPException(
                status_code=400, detail=f"Invalid image upload: {image.filename}"
            ) from exc

    model = _load_gatekeeper_model()
    probability = await run_in_threadpool(_score_gatekeeper, model, pil_images)
    status = (
        "detected"
        if probability >= 0.65
        else "uncertain"
        if probability >= 0.30
        else "not_detected"
    )
    return {
        "status": status,
        "detected": status == "detected",
        "probability": probability,
    }


@app.post("/predict")
async def predict(
    images: List[UploadFile] = File(...),
    sex: int = Form(0),
    age_months: int = Form(24),
):
    if not images:
        raise HTTPException(status_code=400, detail="At least one image is required.")
    if len(images) > 5:
        images = images[:5]

    model, model_type = _load_model()

    pil_images = []
    for f in images:
        data = await f.read()
        pil_images.append(Image.open(io.BytesIO(data)).convert("RGB"))

    return await run_in_threadpool(
        _run_inference, model, model_type, pil_images, sex, age_months
    )
