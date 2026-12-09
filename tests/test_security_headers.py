from app import create_app


def test_security_headers_present():
    app = create_app({"TESTING": True, "NEXANOTES_DB": ":memory:"})
    client = app.test_client()
    resp = client.get("/")

    assert "Content-Security-Policy" in resp.headers
    assert resp.headers.get("X-Frame-Options") == "DENY"
    assert resp.headers.get("X-Content-Type-Options") == "nosniff"
    assert "Permissions-Policy" in resp.headers