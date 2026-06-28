FROM mcr.microsoft.com/playwright/python:v1.44.0-jammy

WORKDIR /app
COPY . .

RUN pip install --no-cache-dir flask playwright requests gunicorn

# Installa solo Chromium (già incluso nell'immagine base, ma esplicitiamo)
RUN playwright install chromium --with-deps

# Render inietta $PORT a runtime; il default 8080 serve solo per test locali
EXPOSE 8080

# Gunicorn è più robusto di Flask dev-server in produzione.
# --timeout 120 perché Playwright può impiegare 30-60 s per risposta.
CMD gunicorn app:app \
      --bind 0.0.0.0:${PORT:-8080} \
      --workers 1 \
      --threads 4 \
      --timeout 120 \
      --log-level info
