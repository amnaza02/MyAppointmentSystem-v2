from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import subprocess
import threading
import asyncio
import json

app = FastAPI(title="Clinic MCP Bridge")

# إعداد CORS للسماح لـ Flutter بالاتصال
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# نماذج البيانات
class AppointmentRequest(BaseModel):
    patient_name: str
    phone: str
    date: str
    time: str
    service_type: str = "Cosmetic Consultation"

class VoiceRequest(BaseModel):
    audio_text: str
    patient_phone: str

# تشغيل MCP Server في الخلفية
def run_mcp_server():
    try:
        subprocess.run(["python", "mcp_server.py"], check=True)
    except Exception as e:
        print(f"MCP Server error: {e}")

# بدء MCP Server مع التطبيق
@app.on_event("startup")
async def startup_event():
    thread = threading.Thread(target=run_mcp_server, daemon=True)
    thread.start()
    print("🚀 MCP Server started in background")

# الروابط للـ Flutter
@app.get("/")
def home():
    return {"status": "Clinic MCP Bridge Running"}

@app.post("/book-appointment")
async def book_appointment(request: AppointmentRequest):
    """Booking an appointment from Flutter"""
    # هنا سيتم التواصل مع MCP Server
    return {
        "status": "success",
        "message": "Appointment booking feature ready",
        "patient": request.patient_name,
        "date": request.date,
        "time": request.time
    }

@app.post("/process-voice")
async def process_voice(request: VoiceRequest):
    """Processing the audio request from Flutter"""
    # هنا سيتم معالجة النص الصوتي باستخدام AI Agent
    return {
        "status": "success", 
        "response": f"AI Agent received: {request.audio_text}",
        "action": "book_appointment"
    }

@app.get("/available-slots/{date}")
async def get_available_slots(date: str):
    """Getting the available times"""
    return {
        "date": date,
        "available_slots": ["09:00", "10:00", "11:00", "14:00", "15:00"],
        "status": "available"
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)