import os

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.engine import Engine
from sqlalchemy.orm import sessionmaker

from database import Base, get_db
from main import app

ADMIN_KEY = 'test-admin-key-only-for-tests-12345'
TEST_DB_PATH = 'test_fb_barbershop.db'
TEST_DATABASE_URL = f'sqlite:///./{TEST_DB_PATH}'


def build_client() -> tuple[TestClient, Engine]:
    engine = create_engine(
        TEST_DATABASE_URL,
        connect_args={'check_same_thread': False},
    )
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

    Base.metadata.drop_all(bind=engine)
    Base.metadata.create_all(bind=engine)

    def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    os.environ['BARBER_ADMIN_KEY'] = ADMIN_KEY
    return TestClient(app, headers={'X-Admin-Key': ADMIN_KEY}), engine


def teardown_client(engine: Engine) -> None:
    app.dependency_overrides.clear()
    os.environ.pop('BARBER_ADMIN_KEY', None)
    Base.metadata.drop_all(bind=engine)
    engine.dispose()
    if os.path.exists(TEST_DB_PATH):
        os.remove(TEST_DB_PATH)


def test_create_appointment() -> None:
    client, session_factory = build_client()
    try:
        payload = {
            'client_name': 'Client Test',
            'client_email': 'client@example.com',
            'client_phone': '438-555-1234',
            'service': 'Coupe de cheveux',
            'appointment_date': '2026-07-30',
            'appointment_time': '14:00',
        }

        response = client.post('/appointments', json=payload)

        assert response.status_code == 201
        data = response.json()
        assert data['status'] == 'pending'
        assert data['client_name'] == payload['client_name']
    finally:
        teardown_client(session_factory)


def test_get_appointments_list() -> None:
    client, session_factory = build_client()
    try:
        payload = {
            'client_name': 'Client Test',
            'client_email': 'client@example.com',
            'client_phone': '438-555-1234',
            'service': 'Coupe de cheveux',
            'appointment_date': '2026-07-30',
            'appointment_time': '14:00',
        }
        client.post('/appointments', json=payload)

        response = client.get('/appointments')

        assert response.status_code == 200
        assert len(response.json()) == 1
    finally:
        teardown_client(session_factory)


def test_duplicate_slot_returns_409() -> None:
    client, session_factory = build_client()
    try:
        payload = {
            'client_name': 'Client Test',
            'client_email': 'client@example.com',
            'client_phone': '438-555-1234',
            'service': 'Coupe de cheveux',
            'appointment_date': '2026-07-30',
            'appointment_time': '14:00',
        }
        client.post('/appointments', json=payload)

        response = client.post('/appointments', json=payload)

        assert response.status_code == 409
    finally:
        teardown_client(session_factory)


def test_accept_appointment() -> None:
    client, session_factory = build_client()
    try:
        payload = {
            'client_name': 'Client Test',
            'client_email': 'client@example.com',
            'client_phone': '438-555-1234',
            'service': 'Coupe de cheveux',
            'appointment_date': '2026-07-30',
            'appointment_time': '14:00',
        }
        created = client.post('/appointments', json=payload).json()

        response = client.patch(
            f"/appointments/{created['id']}/status",
            json={'status': 'accepted'},
        )

        assert response.status_code == 200
        assert response.json()['status'] == 'accepted'
    finally:
        teardown_client(session_factory)


def test_refuse_appointment() -> None:
    client, session_factory = build_client()
    try:
        payload = {
            'client_name': 'Client Test',
            'client_email': 'client@example.com',
            'client_phone': '438-555-1234',
            'service': 'Coupe de cheveux',
            'appointment_date': '2026-07-30',
            'appointment_time': '14:00',
        }
        created = client.post('/appointments', json=payload).json()

        response = client.patch(
            f"/appointments/{created['id']}/status",
            json={'status': 'refused'},
        )

        assert response.status_code == 200
        assert response.json()['status'] == 'refused'
    finally:
        teardown_client(session_factory)


def test_delete_nonexistent_returns_404() -> None:
    client, session_factory = build_client()
    try:
        response = client.delete('/appointments/9999')

        assert response.status_code == 404
    finally:
        teardown_client(session_factory)


def test_public_availability_and_admin_access() -> None:
    client, engine = build_client()
    try:
        payload = {
            'client_name': 'Client Test', 'client_email': 'client@example.com',
            'client_phone': '438-555-1234', 'service': 'Coupe de cheveux',
            'appointment_date': '2026-07-30', 'appointment_time': '14:00',
        }
        created = client.post('/appointments', json=payload).json()
        public = TestClient(app)
        assert public.get('/appointments').status_code == 401
        assert public.get(f"/appointments/{created['id']}").status_code == 401
        assert public.patch(f"/appointments/{created['id']}/status", json={'status': 'accepted'}).status_code == 401
        assert public.delete(f"/appointments/{created['id']}").status_code == 401
        response = public.get('/appointments/availability', params={'day': '2026-07-30'})
        assert response.status_code == 200
        assert response.json() == {'unavailable': ['14:00']}
    finally:
        teardown_client(engine)
