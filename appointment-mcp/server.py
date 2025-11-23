from fastapi import FastAPI
from pydantic import BaseModel
from google.oauth2 import service_account
from googleapiclient.discovery import build

# Load credentials
SERVICE_ACCOUNT_FILE = "credentials.json"
SCOPES = ["https://www.googleapis.com/auth/calendar"]

credentials = service_account.Credentials.from_service_account_file(
    SERVICE_ACCOUNT_FILE, scopes=SCOPES
)

calendar_service = build("calendar", "v3", credentials=credentials)
CALENDAR_ID = "primary"

app = FastAPI()

class EventModel(BaseModel):
    summary: str
    date: str
    start_time: str
    end_time: str

@app.get("/events")
def list_events():
    try:
        events_result = calendar_service.events().list(
            calendarId=CALENDAR_ID,
            singleEvents=True,
            orderBy="startTime"
        ).execute()

        events = events_result.get("items", [])

        if not events:
            return {"events": []}

        event_list = []
        for event in events:
            event_list.append({
                "summary": event.get("summary", "No title"),
                "start": event["start"].get("dateTime", event["start"].get("date"))
            })

        return {"events": event_list}

    except Exception as e:
        return {"error": str(e)}

@app.post("/events/create")
def create_event(data: EventModel):
    try:
        event_body = {
            "summary": data.summary,
            "start": {
                "dateTime": f"{data.date}T{data.start_time}:00",
                "timeZone": "Africa/Algiers"
            },
            "end": {
                "dateTime": f"{data.date}T{data.end_time}:00",
                "timeZone": "Africa/Algiers"
            }
        }

        event = calendar_service.events().insert(
            calendarId=CALENDAR_ID, body=event_body
        ).execute()

        return {"status": "created", "event_id": event["id"]}

    except Exception as e:
        return {"error": str(e)}
