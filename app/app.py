import json, os, time, logging, uuid
from pathlib import Path
from flask import Flask, jsonify, render_template, request, g
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST
app = Flask(__name__)
logging.basicConfig(level=logging.INFO, format='%(asctime)s %(levelname)s %(message)s')
DATA = Path(__file__).parent / 'data' / 'solar_data.json'
VERSION = os.getenv('APP_VERSION', '1.0.0')
REQUESTS = Counter('greengrid_http_requests_total','HTTP requests',['method','endpoint','status'])
LATENCY = Histogram('greengrid_http_request_duration_seconds','HTTP request duration',['endpoint'])
@app.before_request
def before():
    g.started = time.monotonic(); g.request_id = request.headers.get('X-Request-ID', str(uuid.uuid4()))
@app.after_request
def after(response):
    endpoint = request.path if request.path in ('/','/health','/api/facilities','/api/summary','/metrics','/demo/failure') else 'other'
    REQUESTS.labels(request.method,endpoint,str(response.status_code)).inc()
    LATENCY.labels(endpoint).observe(time.monotonic()-g.started)
    response.headers['X-Request-ID'] = g.request_id
    app.logger.info('request_id=%s path=%s status=%s',g.request_id,endpoint,response.status_code)
    return response
def facilities(): return json.loads(DATA.read_text())
def summary():
    data=facilities()
    return {'total_facilities':len(data),'total_generation_kw':sum(x['generation'] for x in data),'offline_facilities':sum(x['status']=='Offline' for x in data)}
@app.get('/')
def home(): return render_template('index.html', version=VERSION)
@app.get('/api/facilities')
def api_facilities(): return jsonify(facilities())
@app.get('/api/summary')
def api_summary(): return jsonify(summary())
@app.get('/health')
def health():
    if os.getenv('DEMO_FAILURE','false').lower()=='true':
        app.logger.error('Controlled failure mode enabled');return jsonify(status='unhealthy',version=VERSION),503
    return jsonify(status='healthy',version=VERSION),200
@app.get('/demo/failure')
def demo_failure():
    if os.getenv('DEMO_FAILURE','false').lower()!='true': return jsonify(error='Failure demo disabled'),403
    app.logger.error('Simulated application failure');return jsonify(error='Simulated failure'),503
@app.get('/metrics')
def metrics(): return generate_latest(),200,{'Content-Type':CONTENT_TYPE_LATEST}
if __name__=='__main__': app.run(host='0.0.0.0',port=int(os.getenv('PORT','5000')))
