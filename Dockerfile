FROM python:3.12-slim
WORKDIR /srv
COPY app/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ ./
RUN useradd -r -u 10001 greengrid && chown -R greengrid:greengrid /srv
USER greengrid
ENV PORT=5000 APP_VERSION=1.0.0
EXPOSE 5000
HEALTHCHECK --interval=30s --timeout=3s CMD python -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:5000/health',timeout=2)" || exit 1
CMD ["gunicorn","--bind","0.0.0.0:5000","--workers","2","app:app"]
