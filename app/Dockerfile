FROM python:3.12-slim

WORKDIR /app

RUN useradd --create-home appuser

COPY logsum.py .

RUN mkdir /out && chown appuser:appuser /out

USER appuser

ENTRYPOINT ["python", "logsum.py"]