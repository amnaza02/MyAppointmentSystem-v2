import asyncio
import json
from mcp.server import Server
from mcp.server.stdio import stdio_server
from mcp.types import Tool, TextContent
import googleapiclient.discovery
from google.oauth2 import service_account
from datetime import datetime, timedelta

# ==================== Google Calendar Setup ====================
SERVICE_ACCOUNT_FILE = "credentials.json"
SCOPES = ["https://www.googleapis.com/auth/calendar"]
CALENDAR_ID = "primary"

credentials = service_account.Credentials.from_service_account_file(
    SERVICE_ACCOUNT_FILE, scopes=SCOPES
)
calendar_service = googleapiclient.discovery.build("calendar", "v3", credentials=credentials)

# ==================== MCP Server ====================
server = Server("clinic-appointment-server")

@server.list_tools()
async def handle_list_tools():
    """Define available tools"""
    return [
        {
            "name": "get_available_slots",
            "description": "Get available time slots for a specific date",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "date": {
                        "type": "string", 
                        "description": "Date in YYYY-MM-DD format"
                    }
                },
                "required": ["date"]
            }
        },
        {
            "name": "book_appointment",
            "description": "Book a new clinic appointment",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "patient_name": {"type": "string"},
                    "phone": {"type": "string"},
                    "date": {"type": "string"},
                    "time": {"type": "string"},
                    "service_type": {"type": "string", "default": "Cosmetic Consultation"}
                },
                "required": ["patient_name", "phone", "date", "time"]
            }
        },
        {
            "name": "list_appointments",
            "description": "List all appointments for a specific date",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "date": {
                        "type": "string",
                        "description": "Date in YYYY-MM-DD format (optional)"
                    }
                }
            }
        },
        {
            "name": "cancel_appointment",
            "description": "Cancel an appointment",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "event_id": {"type": "string"}
                },
                "required": ["event_id"]
            }
        }
    ]

@server.call_tool()
async def handle_call_tool(name: str, arguments: dict):
    """Handle tool calls"""
    
    if name == "get_available_slots":
        date = arguments.get("date")
        return await get_available_slots(date)
    
    elif name == "book_appointment":
        return await book_appointment(
            arguments["patient_name"],
            arguments["phone"],
            arguments["date"],
            arguments["time"],
            arguments.get("service_type", "Cosmetic Consultation")
        )
    
    elif name == "list_appointments":
        date = arguments.get("date")
        return await list_appointments(date)
    
    elif name == "cancel_appointment":
        return await cancel_appointment(arguments["event_id"])
    
    else:
        return [TextContent(type="text", text=f"Tool {name} not found")]

# ==================== Tool Implementations ====================
async def get_available_slots(date: str):
    """Get available time slots"""
    try:
        start_time = f"{date}T00:00:00Z"
        end_time = f"{date}T23:59:59Z"
        
        events_result = calendar_service.events().list(
            calendarId=CALENDAR_ID,
            timeMin=start_time,
            timeMax=end_time,
            singleEvents=True,
            orderBy="startTime"
        ).execute()
        
        existing_events = events_result.get('items', [])
        
        # Available times from 9 AM to 5 PM
        all_slots = [f"{hour:02d}:00" for hour in range(9, 17)]
        
        # Remove booked slots
        booked_slots = []
        for event in existing_events:
            start = event['start'].get('dateTime', event['start'].get('date'))
            if 'T' in start:
                event_time = start.split('T')[1][:5]
                booked_slots.append(event_time)
        
        available = [slot for slot in all_slots if slot not in booked_slots]
        
        if available:
            slots_text = "\n".join([f"• {slot}" for slot in available])
            message = f"Available slots for {date}:\n{slots_text}"
        else:
            message = f"No available slots for {date}"
        
        return [TextContent(type="text", text=message)]
    
    except Exception as e:
        return [TextContent(type="text", text=f"Error getting available slots: {str(e)}")]

async def book_appointment(patient_name: str, phone: str, date: str, time: str, service_type: str):
    """Book a new appointment"""
    try:
        event_body = {
            'summary': f'Appointment - {patient_name} - {service_type}',
            'description': f'Phone: {phone}',
            'start': {
                'dateTime': f"{date}T{time}:00",
                'timeZone': 'Africa/Algiers',
            },
            'end': {
                'dateTime': f"{date}T{(datetime.strptime(time, '%H:%M') + timedelta(hours=1)).strftime('%H:%M')}:00",
                'timeZone': 'Africa/Algiers',
            },
        }
        
        event = calendar_service.events().insert(
            calendarId=CALENDAR_ID,
            body=event_body
        ).execute()
        
        message = f"✅ Appointment booked successfully!\nName: {patient_name}\nDate: {date}\nTime: {time}\nBooking ID: {event['id']}"
        return [TextContent(type="text", text=message)]
    
    except Exception as e:
        return [TextContent(type="text", text=f"Error booking appointment: {str(e)}")]

async def list_appointments(date: str = None):
    """List appointments"""
    try:
        if date:
            start_time = f"{date}T00:00:00Z"
            end_time = f"{date}T23:59:59Z"
        else:
            start_time = datetime.now().isoformat() + 'Z'
            end_time = (datetime.now() + timedelta(days=30)).isoformat() + 'Z'
        
        events_result = calendar_service.events().list(
            calendarId=CALENDAR_ID,
            timeMin=start_time,
            timeMax=end_time,
            singleEvents=True,
            orderBy="startTime"
        ).execute()
        
        events = events_result.get('items', [])
        
        if not events:
            return [TextContent(type="text", text="No appointments found")]
        
        events_list = []
        for event in events:
            summary = event.get('summary', 'No title')
            start = event['start'].get('dateTime', event['start'].get('date'))
            event_id = event['id']
            
            if 'T' in start:
                event_date = start.split('T')[0]
                event_time = start.split('T')[1][:5]
                events_list.append(f"• {summary} - {event_date} {event_time} (ID: {event_id})")
            else:
                events_list.append(f"• {summary} - {start} (ID: {event_id})")
        
        message = "Appointments:\n" + "\n".join(events_list)
        return [TextContent(type="text", text=message)]
    
    except Exception as e:
        return [TextContent(type="text", text=f"Error listing appointments: {str(e)}")]

async def cancel_appointment(event_id: str):
    """Cancel an appointment"""
    try:
        calendar_service.events().delete(
            calendarId=CALENDAR_ID,
            eventId=event_id
        ).execute()
        
        return [TextContent(type="text", text="✅ Appointment cancelled successfully")]
    
    except Exception as e:
        return [TextContent(type="text", text=f"Error cancelling appointment: {str(e)}")]

# ==================== Main Function ====================
async def main():
    """Main function to run the MCP server"""
    async with stdio_server() as (read_stream, write_stream):
        await server.run(
            read_stream,
            write_stream,
            server.create_initialization_options()
        )

if __name__ == "__main__":
    asyncio.run(main())