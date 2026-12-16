FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTEST_EXPLORER_CONFIG=/app/config/projects.json \
    PYTEST_EXPLORER_DATA_DIR=/data

WORKDIR /app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY pytest_explorer ./pytest_explorer
COPY config ./config

RUN useradd --create-home --uid 10001 app \
    && mkdir -p /data \
    && chown app:app /data

VOLUME ["/data"]
EXPOSE 8080
USER app

CMD ["python", "-m", "pytest_explorer"]
