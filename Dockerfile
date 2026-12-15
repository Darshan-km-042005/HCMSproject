FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["sh","-c","[ -f /data/.ready ] || { python init_db.py && touch /data/.ready; }; flask --app app run --host 0.0.0.0"]
