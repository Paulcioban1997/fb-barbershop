from datetime import datetime

from pydantic import BaseModel, ConfigDict, EmailStr, field_validator


class AppointmentCreate(BaseModel):
    client_name: str
    client_email: EmailStr
    client_phone: str
    service: str
    appointment_date: str
    appointment_time: str

    @field_validator(
        "client_name",
        "client_phone",
        "service",
        "appointment_date",
        "appointment_time",
        mode="before",
    )
    @classmethod
    def validate_non_empty_text(cls, value: str) -> str:
        if not isinstance(value, str):
            raise ValueError("Ce champ doit etre une chaine de caracteres")
        cleaned_value = value.strip()
        if not cleaned_value:
            raise ValueError("Ce champ ne peut pas etre vide")
        return cleaned_value


class AppointmentResponse(BaseModel):
    id: int
    client_name: str
    client_email: EmailStr
    client_phone: str
    service: str
    appointment_date: str
    appointment_time: str
    status: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class AppointmentStatusUpdate(BaseModel):
    status: str

    @field_validator("status")
    @classmethod
    def validate_status(cls, value: str) -> str:
        cleaned_value = value.strip().lower()
        if cleaned_value not in {"accepted", "refused"}:
            raise ValueError("Le statut doit etre 'accepted' ou 'refused'")
        return cleaned_value
