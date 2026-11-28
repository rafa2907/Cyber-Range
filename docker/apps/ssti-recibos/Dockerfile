FROM python:3.11-slim
RUN pip install --no-cache-dir flask==3.0.3
WORKDIR /app
COPY app.py /app/app.py
COPY nota_plantilla.conf /app/nota_plantilla.conf
EXPOSE 8080
CMD ["python3", "/app/app.py"]
