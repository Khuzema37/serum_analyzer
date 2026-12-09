FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY api/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY api/ ./api/
COPY results_mobilenet_vs_efficientnet_multimodal_regression/mobile/mobilenetv3_small_multimodal_reg_combined.ptl \
     ./results_mobilenet_vs_efficientnet_multimodal_regression/mobile/mobilenetv3_small_multimodal_reg_combined.ptl

CMD ["/bin/sh", "-c", "exec uvicorn api.server:app --host 0.0.0.0 --port ${PORT:-8080}"]
