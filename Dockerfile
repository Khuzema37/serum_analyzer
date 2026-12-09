FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY api/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY api/ ./api/
COPY models/model.ptl ./models/model.ptl
COPY models/serum_gatekeeper.ptl ./models/serum_gatekeeper.ptl

CMD ["/bin/sh", "-c", "exec uvicorn api.server:app --host 0.0.0.0 --port ${PORT:-8080}"]
