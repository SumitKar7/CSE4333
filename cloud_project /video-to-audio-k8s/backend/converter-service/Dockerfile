FROM python:3.10

RUN apt-get update && apt-get install -y ffmpeg

WORKDIR /app

COPY app/ /app/

RUN pip install -r requirements.txt

CMD ["python3", "worker.py"]
