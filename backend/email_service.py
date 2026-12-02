from html import escape
import hashlib
import hmac
import os
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText

from dotenv import load_dotenv

load_dotenv()


def _smtp_settings() -> dict[str, str | int]:
    return {
        "host": os.getenv("SMTP_HOST", ""),
        "port": int(os.getenv("SMTP_PORT", "587")),
        "username": os.getenv("SMTP_USERNAME", ""),
        "password": os.getenv("SMTP_PASSWORD", ""),
        "barber_email": os.getenv("BARBER_EMAIL", ""),
        "from_email": os.getenv("SMTP_FROM", os.getenv("BARBER_EMAIL", "")),
    }


def _build_token(appointment_id: int, decision: str) -> str:
    secret = os.getenv("APPOINTMENT_ACTION_SECRET", "")
    if len(secret) < 24 or secret == "change-me-in-production":
        raise ValueError("Appointment action secret not configured")
    payload = f"{appointment_id}:{decision}".encode("utf-8")
    return hmac.new(secret.encode("utf-8"), payload, hashlib.sha256).hexdigest()


def verify_action_token(appointment_id: int, decision: str, token: str) -> bool:
    try:
        expected_token = _build_token(appointment_id, decision)
    except ValueError:
        return False
    return hmac.compare_digest(expected_token, token)


def decision_link(appointment_id: int, decision: str) -> str:
    backend_base_url = os.getenv("BACKEND_PUBLIC_URL", "http://127.0.0.1:8000")
    token = _build_token(appointment_id, decision)
    return (
        f"{backend_base_url}/appointments/{appointment_id}/email-decision"
        f"?decision={decision}&token={token}"
    )


def _send_email(to_email: str, subject: str, text_body: str, html_body: str) -> bool:
    settings = _smtp_settings()
    host = settings["host"]
    from_email = settings["from_email"]

    if not host or not to_email or not from_email:
        return False

    message = MIMEMultipart("alternative")
    message["Subject"] = subject
    message["From"] = str(from_email)
    message["To"] = to_email
    message.attach(MIMEText(text_body, "plain", "utf-8"))
    message.attach(MIMEText(html_body, "html", "utf-8"))

    try:
        with smtplib.SMTP(str(host), int(settings["port"]), timeout=15) as server:
            server.starttls()
            username = str(settings["username"]) if settings["username"] else ""
            password = str(settings["password"]) if settings["password"] else ""
            if username and password:
                server.login(username, password)
            server.sendmail(str(from_email), [to_email], message.as_string())
        return True
    except Exception:
        return False


def send_appointment_email(
    appointment_id: int,
    client_name: str,
    client_email: str,
    client_phone: str,
    service: str,
    appointment_date: str,
    appointment_time: str,
) -> bool:
    settings = _smtp_settings()
    barber_email = str(settings["barber_email"]) if settings["barber_email"] else ""
    if not barber_email:
        return False

    try:
        accept_link = decision_link(appointment_id, "accepted")
        refuse_link = decision_link(appointment_id, "refused")
    except ValueError:
        return False

    subject = f"Nouvelle demande de rendez-vous - {client_name}"
    text_body = (
        "Nouvelle demande de rendez-vous\n\n"
        f"Client: {client_name}\n"
        f"Courriel: {client_email}\n"
        f"Telephone: {client_phone}\n"
        f"Service: {service}\n"
        f"Date: {appointment_date}\n"
        f"Heure: {appointment_time}\n\n"
        f"Accepter: {accept_link}\n"
        f"Refuser: {refuse_link}\n"
    )

    html_body = f"""
    <html>
      <body style=\"font-family: Arial, sans-serif;\">
        <h2>Nouvelle demande de rendez-vous</h2>
        <p><strong>Client:</strong> {escape(client_name, quote=True)}</p>
        <p><strong>Courriel:</strong> {escape(client_email, quote=True)}</p>
        <p><strong>Telephone:</strong> {escape(client_phone, quote=True)}</p>
        <p><strong>Service:</strong> {escape(service, quote=True)}</p>
        <p><strong>Date:</strong> {escape(appointment_date, quote=True)}</p>
        <p><strong>Heure:</strong> {escape(appointment_time, quote=True)}</p>
        <p>
          <a href=\"{escape(accept_link, quote=True)}\" style=\"padding:10px 16px;background:#2e7d32;color:#fff;text-decoration:none;border-radius:6px;\">Accepter</a>
          <a href=\"{escape(refuse_link, quote=True)}\" style=\"margin-left:10px;padding:10px 16px;background:#c62828;color:#fff;text-decoration:none;border-radius:6px;\">Refuser</a>
        </p>
      </body>
    </html>
    """

    return _send_email(barber_email, subject, text_body, html_body)


def send_client_status_email(
    client_email: str,
    client_name: str,
    service: str,
    appointment_date: str,
    appointment_time: str,
    status: str,
) -> bool:
    decision_label = "accepte" if status == "accepted" else "refuse"
    subject = f"Votre rendez-vous est {decision_label} - FB Barbershop"
    text_body = (
        f"Bonjour {client_name},\n\n"
        f"Votre rendez-vous pour {service} le {appointment_date} a {appointment_time} est {decision_label}.\n"
        "Merci de votre confiance.\n"
    )

    html_body = f"""
    <html>
      <body style=\"font-family: Arial, sans-serif;\">
        <p>Bonjour {escape(client_name, quote=True)},</p>
        <p>
          Votre rendez-vous pour <strong>{escape(service, quote=True)}</strong><br/>
          le <strong>{escape(appointment_date, quote=True)}</strong> a <strong>{escape(appointment_time, quote=True)}</strong><br/>
          est <strong>{decision_label}</strong>.
        </p>
        <p>Merci de votre confiance.</p>
      </body>
    </html>
    """

    return _send_email(client_email, subject, text_body, html_body)
