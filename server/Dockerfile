FROM python:3.12-slim
RUN apt-get update && apt-get install -y ffmpeg
COPY --from=denoland/deno:bin /deno /usr/local/bin/deno
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY server.py .
CMD uvicorn server:app --host 0.0.0.0 --port ${PORT:-8000}
