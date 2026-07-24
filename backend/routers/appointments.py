from fastapi import APIRouter, Depends, HTTPException, Query, status
from fastapi.responses import HTMLResponse
from sqlalchemy.orm import Session

from database import get_db
from email_service import send_appointment_email, send_client_status_email, verify_action_token
from models import Appointment
from schemas import AppointmentCreate, AppointmentResponse, AppointmentStatusUpdate

router = APIRouter(prefix="/appointments", tags=["Appointments"])


@router.post("", response_model=AppointmentResponse, status_code=status.HTTP_201_CREATED)
def create_appointment(payload: AppointmentCreate, db: Session = Depends(get_db)) -> Appointment:
    existing_appointment = (
        db.query(Appointment)
        .filter(
            Appointment.appointment_date == payload.appointment_date,
            Appointment.appointment_time == payload.appointment_time,
            Appointment.status.in_(["pending", "accepted"]),
        )
        .first()
    )

    if existing_appointment:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ce creneau est deja reserve.",
        )

    appointment = Appointment(
        client_name=payload.client_name,
        client_email=str(payload.client_email),
        client_phone=payload.client_phone,
        service=payload.service,
        appointment_date=payload.appointment_date,
        appointment_time=payload.appointment_time,
        status="pending",
    )

    db.add(appointment)
    db.commit()
    db.refresh(appointment)

    send_appointment_email(
        appointment_id=appointment.id,
        client_name=appointment.client_name,
        client_email=appointment.client_email,
        client_phone=appointment.client_phone,
        service=appointment.service,
        appointment_date=appointment.appointment_date,
        appointment_time=appointment.appointment_time,
    )

    return appointment


@router.get("", response_model=list[AppointmentResponse])
def list_appointments(db: Session = Depends(get_db)) -> list[Appointment]:
    return db.query(Appointment).order_by(Appointment.created_at.desc()).all()


@router.get("/{appointment_id}", response_model=AppointmentResponse)
def get_appointment(appointment_id: int, db: Session = Depends(get_db)) -> Appointment:
    appointment = db.query(Appointment).filter(Appointment.id == appointment_id).first()
    if not appointment:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Rendez-vous introuvable.",
        )
    return appointment


@router.patch("/{appointment_id}/status", response_model=AppointmentResponse)
def update_appointment_status(
    appointment_id: int,
    payload: AppointmentStatusUpdate,
    db: Session = Depends(get_db),
) -> Appointment:
    appointment = db.query(Appointment).filter(Appointment.id == appointment_id).first()
    if not appointment:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Rendez-vous introuvable.",
        )

    appointment.status = payload.status
    db.commit()
    db.refresh(appointment)

    send_client_status_email(
        client_email=appointment.client_email,
        client_name=appointment.client_name,
        service=appointment.service,
        appointment_date=appointment.appointment_date,
        appointment_time=appointment.appointment_time,
        status=appointment.status,
    )

    return appointment


@router.delete("/{appointment_id}")
def delete_appointment(appointment_id: int, db: Session = Depends(get_db)) -> dict[str, str]:
    appointment = db.query(Appointment).filter(Appointment.id == appointment_id).first()
    if not appointment:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Rendez-vous introuvable.",
        )

    db.delete(appointment)
    db.commit()
    return {"message": "Rendez-vous supprime avec succes."}


@router.get("/{appointment_id}/email-decision", response_class=HTMLResponse)
def decide_appointment_from_email(
    appointment_id: int,
    decision: str = Query(..., pattern="^(accepted|refused)$"),
    token: str = Query(...),
    db: Session = Depends(get_db),
) -> str:
    if not verify_action_token(appointment_id, decision, token):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Lien invalide")

    appointment = db.query(Appointment).filter(Appointment.id == appointment_id).first()
    if not appointment:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Rendez-vous introuvable.",
        )

    if appointment.status != "pending":
        label = "accepte" if appointment.status == "accepted" else "refuse"
        return (
            "<h2>Decision deja prise</h2>"
            f"<p>Ce rendez-vous a deja ete {label}.</p>"
        )

    appointment.status = decision
    db.commit()
    db.refresh(appointment)

    send_client_status_email(
        client_email=appointment.client_email,
        client_name=appointment.client_name,
        service=appointment.service,
        appointment_date=appointment.appointment_date,
        appointment_time=appointment.appointment_time,
        status=appointment.status,
    )

    label = "accepte" if decision == "accepted" else "refuse"
    return (
        "<h2>Decision enregistree</h2>"
        f"<p>Le rendez-vous de {appointment.client_name} a ete {label}.</p>"
    )
