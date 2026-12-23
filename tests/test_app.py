import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'app'))
from app import app
import pytest
@pytest.fixture
def client(): return app.test_client()
def test_health(client,monkeypatch):
 monkeypatch.delenv('DEMO_FAILURE',raising=False)
 assert client.get('/health').status_code==200
def test_facilities(client):
 data=client.get('/api/facilities').get_json()
 assert len(data)==3 and data[0]['name']=='Coimbatore Solar Park'
def test_generation(client):
 assert client.get('/api/summary').get_json()['total_generation_kw']==690
def test_offline(client):
 assert client.get('/api/summary').get_json()['offline_facilities']==1
def test_failure(client,monkeypatch):
 monkeypatch.setenv('DEMO_FAILURE','true')
 assert client.get('/health').status_code==503
