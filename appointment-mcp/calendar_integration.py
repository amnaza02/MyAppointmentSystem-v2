# calendar_integration.py - Google Calendar integration
import os
from google.oauth2 import service_account
from googleapiclient.discovery import build
from datetime import datetime, timedelta

class CalendarManager:
    def __init__(self, credentials_file: str = "credentials.json"):
        self.credentials_file = credentials_file
        self.service = None
        self.calendar_id = "primary"
        self._authenticate()
    
    def _authenticate(self):
        """Authenticate with Google Calendar API"""
        try:
            credentials = service_account.Credentials.from_service_account_file(
                self.credentials_file,
                scopes=['https://www.googleapis.com/auth/calendar']
            )
            self.service = build('calendar', 'v3', credentials=credentials)
            print("✅ Google Calendar authenticated successfully!")
        except Exception as e:
            print(f"❌ Calendar authentication failed: {e}")
            self.service = None
    
    def create_appointment(self, name: str, phone: str, date: str, time: str, service: str = "Cosmetic Consultation"):
        """Create appointment in Google Calendar"""
        if not self.service:
            return {"error": "Calendar service not available"}
        
        try:
            # Combine date and time
            start_datetime = f"{date}T{time}:00"
            
            # Calculate end time (1 hour later)
            time_obj = datetime.strptime(time, '%H:%M')
            end_time = (time_obj + timedelta(hours=1)).strftime('%H:%M')
            end_datetime = f"{date}T{end_time}:00"
            
            event = {
                'summary': f'Appointment - {name} - {service}',
                'description': f'Phone: {phone}\nService: {service}',
                'start': {
                    'dateTime': start_datetime,
                    'timeZone': 'Africa/Algiers',
                },
                'end': {
                    'dateTime': end_datetime,
                    'timeZone': 'Africa/Algiers',
                },
            }
            
            created_event = self.service.events().insert(
                calendarId=self.calendar_id,
                body=event
            ).execute()
            
            return {
                "status": "success",
                "event_id": created_event['id'],
                "html_link": created_event.get('htmlLink', ''),
                "message": f"Appointment created successfully! Event ID: {created_event['id']}"
            }
            
        except Exception as e:
            return {"error": f"Failed to create appointment: {str(e)}"}
    
    def get_available_slots(self, date: str):
        """Get available time slots for a date"""
        if not self.service:
            return {"09:00", "10:00", "11:00", "14:00", "15:00", "16:00"}  # Default slots
        
        try:
            start_time = f"{date}T00:00:00Z"
            end_time = f"{date}T23:59:59Z"
            
            events_result = self.service.events().list(
                calendarId=self.calendar_id,
                timeMin=start_time,
                timeMax=end_time,
                singleEvents=True,
                orderBy='startTime'
            ).execute()
            
            events = events_result.get('items', [])
            
            all_slots = {f"{hour:02d}:00" for hour in range(9, 17)}
            
            for event in events:
                start = event['start'].get('dateTime', '')
                if 'T' in start:
                    event_time = start.split('T')[1][:5]
                    all_slots.discard(event_time)
            
            return sorted(list(all_slots))
            
        except Exception as e:
            print(f"Error getting slots: {e}")
            return ["09:00", "10:00", "11:00", "14:00", "15:00", "16:00"]

    def share_calendar_with_me(self, your_email: str):
        """Give your personal email access to the calendar"""
        try:
            acl_rule = {
                'scope': {
                    'type': 'user',
                    'value': your_email
                },
                'role': 'reader'
            }
            
            result = self.service.acl().insert(
                calendarId='primary',
                body=acl_rule
            ).execute()
            
            print(f"✅ Calendar shared successfully with {your_email}")
            print(f"📧 Check your Google Calendar - it should appear soon!")
            return True
            
        except Exception as e:
            print(f"❌ Error sharing calendar: {e}")
            
            try:
                print("🔄 Trying alternative method...")
                return self._create_shared_calendar(your_email)
            except Exception as e2:
                print(f"❌ Alternative method also failed: {e2}")
                return False

    def _create_shared_calendar(self, your_email: str):
        """Create a new shared calendar as alternative"""
        try:
            calendar_body = {
                'summary': 'Appointment Bot Calendar',
                'description': 'Calendar for appointment bookings',
                'timeZone': 'Africa/Algiers'
            }
            
            created_calendar = self.service.calendars().insert(body=calendar_body).execute()
            new_calendar_id = created_calendar['id']
            
            acl_rule = {
                'scope': {
                    'type': 'user',
                    'value': your_email
                },
                'role': 'writer'
            }
            
            self.service.acl().insert(
                calendarId=new_calendar_id,
                body=acl_rule
            ).execute()
            
            print(f"✅ Created new shared calendar for {your_email}")
            print(f"📅 New Calendar ID: {new_calendar_id}")
            
            self.calendar_id = new_calendar_id
            return True
            
        except Exception as e:
            print(f"❌ Failed to create shared calendar: {e}")
            return False

    def create_personal_calendar(self, calendar_name: str = "My Appointment Calendar"):
        """Create a new calendar that you fully control"""
        try:
            calendar_body = {
                'summary': calendar_name,
                'description': 'Calendar for customer appointments',
                'timeZone': 'Africa/Algiers'
            }
            
            created_calendar = self.service.calendars().insert(body=calendar_body).execute()
            new_calendar_id = created_calendar['id']
            
            print(f"✅ Created new calendar: {calendar_name}")
            print(f"📅 Calendar ID: {new_calendar_id}")
            
            self.calendar_id = new_calendar_id
            return new_calendar_id
            
        except Exception as e:
            print(f"❌ Failed to create calendar: {e}")
            return None

# Test calendar integration
if __name__ == "__main__":
    calendar = CalendarManager()
    
    # Test creating an appointment
    if calendar.service:
        result = calendar.create_appointment(
            name="Test User",
            phone="0551234567",
            date="2024-01-20",
            time="14:00",
            service="Consultation"
        )
        print("Appointment creation result:", result)
        
        # Test getting available slots
        slots = calendar.get_available_slots("2024-01-20")
        print("Available slots:", slots)