# ai_agent.py - AI Agent for Clinic
import re
import json
from datetime import datetime
from typing import Dict, List

class ClinicAIAgent:
    def __init__(self):
        self.conversations = {}
        self.services = {
            "cosmetic_consultation": "Consultation",
            "botox": "Botox", 
            "filler": "Filler",
            "laser": "Laser",
            "slimming": "Slimming"
        }
    
    def process_message(self, message: str, user_id: str) -> Dict:
        """Process user message and return intelligent response"""
        
        if user_id not in self.conversations:
            self.conversations[user_id] = {
                "step": "welcome",
                "data": {},
                "history": []
            }
        
        conversation = self.conversations[user_id]
        conversation["history"].append({"user": message, "time": datetime.now().isoformat()})
        
        # Analyze intent
        intent = self._detect_intent(message)
        response = self._generate_response(intent, message, conversation)
        
        conversation["history"].append({"ai": response["message"], "time": datetime.now().isoformat()})
        
        return response
    
    def _detect_intent(self, text: str) -> str:
        """Detect user intent"""
        text = text.lower()
        
        if any(word in text for word in ["hello", "hi", "hey", "good morning", "good afternoon"]):
            return "greeting"
        elif any(word in text for word in ["appointment", "book", "schedule", "reserve"]):
            return "book_appointment"
        elif any(word in text for word in ["price", "cost", "how much", "fee"]):
            return "pricing"
        elif any(word in text for word in ["services", "treatments", "what do you offer"]):
            return "services"
        elif any(word in text for word in ["thanks", "thank you", "ok", "great"]):
            return "thanks"
        else:
            return "unknown"
    
    def _generate_response(self, intent: str, message: str, conversation: Dict) -> Dict:
        """Generate intelligent response"""
        
        if intent == "greeting":
            return {
                "message": " Welcome! I'm your Cosmetic Clinic AI Assistant.\n\nHow can I help you today?\n• Book a new appointment\n• Check pricing\n• Learn about our services",
                "action": "show_options",
                "next_step": "waiting_choice"
            }
        
        elif intent == "book_appointment":
            return self._handle_booking(message, conversation)
        
        elif intent == "pricing":
            prices = {
                "Cosmetic Consultation": "$200",
                "Botox": "Starting from $800", 
                "Filler": "Starting from $1000",
                "Laser Treatments": "Starting from $300"
            }
            price_text = "\n".join([f"• {service}: {price}" for service, price in prices.items()])
            return {
                "message": f"Our service prices:\n\n{price_text}\n\nWhich service would you like to know more about?",
                "action": "show_prices",
                "next_step": "price_details"
            }
        
        elif intent == "services":
            services_text = "\n".join([f"• {service}" for service in self.services.values()])
            return {
                "message": f"Available services:\n\n{services_text}\n\nWhich service interests you?",
                "action": "show_services", 
                "next_step": "service_selection"
            }
        
        else:
            return {
                "message": "I'm sorry, I didn't understand your request. Could you please rephrase?\n\nI can help you with:\n• Booking appointments\n• Pricing information\n• Service details",
                "action": "clarify",
                "next_step": "waiting_clarification"
            }
    
    def _handle_booking(self, message: str, conversation: Dict) -> Dict:
        """Manage booking process"""
        step = conversation["step"]
        
        if step == "welcome" or step == "waiting_choice":
            conversation["step"] = "get_name"
            return {
                "message": "Excellent! I'll help you book an appointment.\nWhat's your name?",
                "action": "request_name",
                "next_step": "get_name"
            }
        
        elif step == "get_name":
            conversation["data"]["name"] = message
            conversation["step"] = "get_phone" 
            return {
                "message": f"Thank you {message}! What's your phone number?",
                "action": "request_phone",
                "next_step": "get_phone"
            }
        
        elif step == "get_phone":
            conversation["data"]["phone"] = message
            conversation["step"] = "get_date"
            return {
                "message": "Which day works for you? (Example: 2024-01-20)",
                "action": "request_date", 
                "next_step": "get_date"
            }
        
        elif step == "get_date":
            if self._validate_date(message):
                conversation["data"]["date"] = message
                conversation["step"] = "get_time"
                return {
                    "message": "What time is convenient? (Example: 14:30)",
                    "action": "request_time",
                    "next_step": "get_time" 
                }
            else:
                return {
                    "message": "Invalid date format. Please use YYYY-MM-DD format",
                    "action": "invalid_date",
                    "next_step": "get_date"
                }
        
        elif step == "get_time":
            if self._validate_time(message):
                conversation["data"]["time"] = message
                conversation["step"] = "confirm"
                
                data = conversation["data"]
                summary = f"Name: {data['name']}\nPhone: {data['phone']}\nDate: {data['date']}\nTime: {data['time']}"
                
                return {
                    "message": f"Please confirm your booking:\n\n{summary}",
                    "action": "confirm_booking",
                    "next_step": "confirmation",
                    "booking_data": data
                }
            else:
                return {
                    "message": "Invalid time format. Please use HH:MM format",
                    "action": "invalid_time",
                    "next_step": "get_time"
                }
        
        else:
            conversation["step"] = "get_name"
            return {
                "message": "Let's start the booking process again. What's your name?",
                "action": "restart_booking",
                "next_step": "get_name"
            }
    
    def _validate_date(self, date_str: str) -> bool:
        """Validate date format"""
        try:
            datetime.strptime(date_str, '%Y-%m-%d')
            return True
        except ValueError:
            return False
    
    def _validate_time(self, time_str: str) -> bool:
        """Validate time format"""
        try:
            datetime.strptime(time_str, '%H:%M')
            return True
        except ValueError:
            return False

# Test the AI Agent
if __name__ == "__main__":
    agent = ClinicAIAgent()
    
    # Test conversation
    test_msgs = ["hello", "I want to book an appointment", "John", "0551234567", "2024-01-20", "14:30"]
    
    for msg in test_msgs:
        response = agent.process_message(msg, "test_user")
        print(f": {msg}")
        print(f": {response['message']}")
        print("---")