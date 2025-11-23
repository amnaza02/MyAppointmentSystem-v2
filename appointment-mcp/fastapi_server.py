from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from datetime import datetime
import uvicorn
from google.oauth2 import service_account
from googleapiclient.discovery import build
import os
from typing import List, Optional

# FastAPI setup
app = FastAPI(title="Appointment MCP API")

# CORS setup for Flutter connection
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Data models
class AppointmentRequest(BaseModel):
    summary: str
    date: str  # YYYY-MM-DD
    start_time: str  # HH:MM
    end_time: str  # HH:MM
    customer_name: str
    customer_phone: str

class AppointmentResponse(BaseModel):
    id: str
    summary: str
    date: str
    start_time: str
    end_time: str
    customer_name: str
    customer_phone: str
    status: str

# Google Calendar service setup
try:
    SERVICE_ACCOUNT_FILE = "credentials.json"
    SCOPES = ["https://www.googleapis.com/auth/calendar"]
    
    credentials = service_account.Credentials.from_service_account_file(
        SERVICE_ACCOUNT_FILE, scopes=SCOPES
    )
    calendar_service = build("calendar", "v3", credentials=credentials)
    CALENDAR_ID = "primary"
    calendar_available = True
    print("✅ Google Calendar connected successfully")
except Exception as e:
    print(f"⚠️ Warning: Cannot connect to Google Calendar: {e}")
    calendar_available = False

# Temporary appointments storage
appointments_store = []

# API Endpoints
@app.get("/")
async def root():
    return {"message": "✅ Beauty Appointment Server is running!", "calendar_available": calendar_available}

@app.get("/api/appointments", response_model=List[AppointmentResponse])
async def get_appointments():
    """Get all appointments"""
    try:
        if calendar_available:
            # Get appointments from Google Calendar
            events_result = calendar_service.events().list(
                calendarId=CALENDAR_ID,
                singleEvents=True,
                orderBy="startTime"
            ).execute()
            events = events_result.get('items', [])
            
            # Convert events to appointments
            appointments = []
            for event in events:
                start = event['start'].get('dateTime', event['start'].get('date'))
                end = event['end'].get('dateTime', event['end'].get('date'))
                
                # Parse customer info from description
                description = event.get('description', '')
                customer_parts = description.split(' - ') if description else []
                customer_name = customer_parts[0] if len(customer_parts) > 0 else 'Customer'
                customer_phone = customer_parts[1] if len(customer_parts) > 1 else ''
                
                appointment = AppointmentResponse(
                    id=event['id'],
                    summary=event.get('summary', 'No title'),
                    date=start.split('T')[0] if 'T' in start else start,
                    start_time=start.split('T')[1][:5] if 'T' in start else "00:00",
                    end_time=end.split('T')[1][:5] if 'T' in end else "00:00",
                    customer_name=customer_name,
                    customer_phone=customer_phone,
                    status="confirmed"
                )
                appointments.append(appointment)
            
            return appointments
        else:
            # Use temporary storage
            return appointments_store
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching appointments: {str(e)}")

@app.post("/api/appointments", response_model=AppointmentResponse)
async def create_appointment(appointment: AppointmentRequest):
    """Create new appointment"""
    try:
        if calendar_available:
            # Create event in Google Calendar
            event_body = {
                'summary': appointment.summary,
                'description': f"{appointment.customer_name} - {appointment.customer_phone}",
                'start': {
                    'dateTime': f"{appointment.date}T{appointment.start_time}:00",
                    'timeZone': 'Africa/Algiers',
                },
                'end': {
                    'dateTime': f"{appointment.date}T{appointment.end_time}:00",
                    'timeZone': 'Africa/Algiers',
                },
            }
            
            event = calendar_service.events().insert(
                calendarId=CALENDAR_ID,
                body=event_body
            ).execute()
            
            # Add to temporary storage
            new_appointment = AppointmentResponse(
                id=event['id'],
                summary=appointment.summary,
                date=appointment.date,
                start_time=appointment.start_time,
                end_time=appointment.end_time,
                customer_name=appointment.customer_name,
                customer_phone=appointment.customer_phone,
                status="confirmed"
            )
            
        else:
            # Use temporary storage only
            import uuid
            appointment_id = str(uuid.uuid4())
            new_appointment = AppointmentResponse(
                id=appointment_id,
                summary=appointment.summary,
                date=appointment.date,
                start_time=appointment.start_time,
                end_time=appointment.end_time,
                customer_name=appointment.customer_name,
                customer_phone=appointment.customer_phone,
                status="confirmed"
            )
        
        appointments_store.append(new_appointment)
        return new_appointment
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error creating appointment: {str(e)}")

@app.delete("/api/appointments/{appointment_id}")
async def delete_appointment(appointment_id: str):
    """Cancel appointment"""
    try:
        if calendar_available:
            # Delete from Google Calendar
            calendar_service.events().delete(
                calendarId=CALENDAR_ID,
                eventId=appointment_id
            ).execute()
        
        # Delete from temporary storage
        global appointments_store
        appointments_store = [apt for apt in appointments_store if apt.id != appointment_id]
        
        return {"message": "✅ Appointment cancelled successfully"}
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error cancelling appointment: {str(e)}")

@app.get("/api/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": "Beauty Appointment API",
        "calendar_connected": calendar_available,
        "timestamp": datetime.now().isoformat()
    }

if __name__ == "__main__":
    print("🚀 Starting Appointment Server on http://localhost:8000")
    print("📚 Available endpoints:")
    print("   GET  / → Server status")
    print("   GET  /api/appointments → Get all appointments")
    print("   POST /api/appointments → Create new appointment")
    print("   DELETE /api/appointments/{id} → Cancel appointment")
    print("   GET  /api/health → Health check")
    uvicorn.run(app, host="0.0.0.0", port=8001)