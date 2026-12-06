from application.app import app


def test_home_endpoint():
    client = app.test_client()

    response = client.get("/")

    assert response.status_code == 200

    data = response.get_json()

    assert data["application"] == "DevOps API"
    assert data["version"] == "1.0.0"
    assert data["environment"] == "development"


def test_liveness_endpoint():
    client = app.test_client()

    response = client.get("/health/live")

    assert response.status_code == 200
    assert response.get_json()["status"] == "alive"


def test_readiness_endpoint():
    client = app.test_client()

    response = client.get("/health/ready")

    assert response.status_code == 200
    assert response.get_json()["status"] == "ready"


def test_information_endpoint():
    client = app.test_client()

    response = client.get("/api/v1/info")

    assert response.status_code == 200

    data = response.get_json()

    assert data["application"] == "DevOps API"
    assert data["version"] == "1.0.0"
    assert isinstance(data["uptime_seconds"], (int, float))
