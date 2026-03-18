import pytest
from app import app


@pytest.fixture
def client():
    """Create a test client for the Flask app."""
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client


def test_hello(client):
    """Test the hello endpoint."""
    response = client.get('/')
    assert response.status_code == 200
    assert b'Hello from Buddha App' in response.data
    assert b'dev' in response.data


def test_health(client):
    """Test the health check endpoint."""
    response = client.get('/health')
    assert response.status_code == 200
    data = response.get_json()
    assert data['status'] == 'healthy'
    assert 'env' in data


def test_version(client):
    """Test the version endpoint."""
    response = client.get('/version')
    assert response.status_code == 200
    data = response.get_json()
    assert data['version'] == '1.0.0'


def test_404(client):
    """Test that non-existent routes return 404."""
    response = client.get('/nonexistent')
    assert response.status_code == 404
