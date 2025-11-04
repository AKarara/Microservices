FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PORT=8080

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt

COPY . .

RUN adduser --disabled-password --gecos "" appuser && chown -R appuser:appuser /app
USER appuser

EXPOSE 8080

# gunicorn entrypoint for the pre-instantiated app in app.main
CMD ["gunicorn","--workers","3","--threads","2","--bind","0.0.0.0:8080","--timeout","60","--graceful-timeout","30","--access-logfile","-","--error-logfile","-","--worker-tmp-dir","/dev/shm","app.main:app"]
