import app as app_module
from app import app

def test_health_returns_ok_200():
    c = app.test_client()
    r = c.get("/health")
    assert r.status_code == 200
    assert r.get_data(as_text=True) == 'ok\n'

def test_visits_returns_1_store_file(tmp_path, monkeypatch):
    monkeypatch.setattr(app_module, "COUNTER_FILE", tmp_path / "visits.txt")
    c = app.test_client()
    r = c.get("/visits")
    data = r.get_json()
    assert r.status_code == 200
    assert data["store"] == "file"

def test_visits_increases(tmp_path, monkeypatch):
    monkeypatch.setattr(app_module, "COUNTER_FILE", tmp_path / "visits.txt")
    c = app.test_client()
    r = c.get("/visits")
    r = c.get("/visits")
    data = r.get_json()
    assert data["visits"] == 2

def test_ready_directory_avail(tmp_path, monkeypatch):
    monkeypatch.setattr(app_module, "COUNTER_FILE", tmp_path / "blocker.txt")
    c = app.test_client()
    r = c.get("/ready")
    data = r.get_json()
    assert r.status_code == 200
    assert data["ready"] == True
    assert data["store"] == f"file:{tmp_path}/blocker.txt"

def test_ready_directory_unavail(tmp_path, monkeypatch):
    blocker = tmp_path / "blocker.txt"
    blocker.write_text("")
    monkeypatch.setattr(app_module, "COUNTER_FILE", blocker / "visits.txt")
    c = app.test_client()
    r = c.get("/ready")
    data = r.get_json()
    assert r.status_code == 503
    assert data["ready"] == False
    assert data["error"]