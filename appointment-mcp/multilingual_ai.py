# multilingual_ai.py - AI Agent with 3 languages
import re
from datetime import datetime
from typing import Dict, List

class MultilingualAIAgent:
    def __init__(self):
        self.conversations = {}
        self.supported_languages = ['en', 'ar', 'fr']
    
    def detect_language(self, text: str) -> str:
        """Auto-detect language from text"""
        text = text.lower()
        
        # Arabic detection
        arabic_chars = r'[\\u0600-\\u06FF]'
        if re.search(arabic_chars, text):
            return 'ar'
        
        # French detection
        french_words = ['bonjour', 'salut', 'merci', 'rendez-vous', 'je voudrais']
        if any(word in text for word in french_words):
            return 'fr'
        
        # Default to English
        return 'en'
    
    def process_message(self, message: str, user_id: str) -> Dict:
        """Process message in detected language"""
        language = self.detect_language(message)
        
        if user_id not in self.conversations:
            self.conversations[user_id] = {
                'language': language,
                'step': 'welcome',
                'data': {},
                'history': []
            }
        
        conversation = self.conversations[user_id]
        conversation['history'].append({'user': message, 'time': datetime.now().isoformat()})
        
        intent = self._detect_intent(message, language)
        response = self._generate_response(intent, message, conversation, language)
        
        conversation['history'].append({'ai': response['message'], 'time': datetime.now().isoformat()})
        
        return response
    
    def _detect_intent(self, text: str, language: str) -> str:
        """Detect intent based on language"""
        text = text.lower()
        
        if language == 'ar':  # Arabic
            if any(word in text for word in ['اهلا', 'مرحبا', 'السلام']):
                return 'greeting'
            elif any(word in text for word in ['موعد', 'حجز', 'احجز']):
                return 'book_appointment'
            elif any(word in text for word in ['سعر', 'تكلفة']):
                return 'pricing'
        
        elif language == 'fr':  # French
            if any(word in text for word in ['bonjour', 'salut', 'hello']):
                return 'greeting'
            elif any(word in text for word in ['rendez-vous', 'réserver', 'appointment']):
                return 'book_appointment'
            elif any(word in text for word in ['prix', 'coût', 'tarif']):
                return 'pricing'
        
        else:  # English (default)
            if any(word in text for word in ['hello', 'hi', 'hey']):
                return 'greeting'
            elif any(word in text for word in ['appointment', 'book', 'schedule']):
                return 'book_appointment'
            elif any(word in text for word in ['price', 'cost', 'how much']):
                return 'pricing'
        
        return 'unknown'
    
    def _generate_response(self, intent: str, message: str, conversation: Dict, language: str) -> Dict:
        """Generate response in the detected language"""
        
        responses = {
            'en': {
                'greeting': "🌸 Welcome! I'm your Cosmetic Clinic AI Assistant. I speak English, Arabic, and French! How can I help you today?",
                'book_start': "Great! I'll help you book an appointment. What's your name?",
                'ask_phone': "Thank you {name}! What's your phone number?",
                'ask_date': "Perfect! Which date works for you? (Example: 2024-01-20)",
                'ask_time': "What time is convenient? (Example: 14:30)",
                'confirm_booking': "Please confirm your booking:\n\nName: {name}\nPhone: {phone}\nDate: {date}\nTime: {time}",
                'pricing': "Our prices:\n• Consultation: $200\n• Botox: from $800\n• Filler: from $1000\n• Laser: from $300"
            },
            'ar': {
                'greeting': "🌸 أهلاً وسهلاً! أنا مساعد عيادة التجميل الذكي. أتحدث العربية، الإنجليزية، والفرنسية! كيف يمكنني مساعدتك؟",
                'book_start': "ممتاز! سأساعدك في حجز موعد. ما هو اسمك؟",
                'ask_phone': "شكراً {name}! ما هو رقم هاتفك؟",
                'ask_date': "أي يوم يناسبك؟ (مثال: 2024-01-20)",
                'ask_time': "ما هو الوقت المناسب؟ (مثال: 14:30)",
                'confirm_booking': "هل تريد تأكيد الحجز؟\n\nالاسم: {name}\nالهاتف: {phone}\nالتاريخ: {date}\nالوقت: {time}",
                'pricing': "أسعار خدماتنا:\n• استشارة تجميل: 200 ريال\n• البوتوكس: يبدأ من 800 ريال\n• الفيلر: يبدأ من 1000 ريال\n• الليزر: يبدأ من 300 ريال"
            },
            'fr': {
                'greeting': "🌸 Bienvenue ! Je suis votre assistant IA pour la clinique esthétique. Je parle français, anglais et arabe ! Comment puis-je vous aider ?",
                'book_start': "Excellent ! Je vais vous aider à prendre un rendez-vous. Quel est votre nom ?",
                'ask_phone': "Merci {name} ! Quel est votre numéro de téléphone ?",
                'ask_date': "Quelle date vous convient ? (Exemple : 2024-01-20)",
                'ask_time': "Quelle heure est convenable ? (Exemple : 14:30)",
                'confirm_booking': "Veuillez confirmer votre réservation :\n\nNom : {name}\nTéléphone : {phone}\nDate : {date}\nHeure : {time}",
                'pricing': "Nos tarifs :\n• Consultation : 200 €\n• Botox : à partir de 800 €\n• Filler : à partir de 1000 €\n• Laser : à partir de 300 €"
            }
        }
        
        lang_responses = responses[language]
        
        if intent == 'greeting':
            return {
                'message': lang_responses['greeting'],
                'action': 'greeting',
                'language': language
            }
        
        elif intent == 'book_appointment':
            return self._handle_booking_flow(message, conversation, language, lang_responses)
        
        elif intent == 'pricing':
            return {
                'message': lang_responses['pricing'],
                'action': 'show_prices',
                'language': language
            }
        
        else:
            return {
                'message': lang_responses['greeting'],
                'action': 'greeting',
                'language': language
            }
    
    def _handle_booking_flow(self, message: str, conversation: Dict, language: str, responses: Dict) -> Dict:
        """Handle booking flow in detected language"""
        step = conversation['step']
        
        if step == 'welcome':
            conversation['step'] = 'get_name'
            return {
                'message': responses['book_start'],
                'action': 'get_name',
                'language': language,
                'next_step': 'get_name'
            }
        
        elif step == 'get_name':
            conversation['data']['name'] = message
            conversation['step'] = 'get_phone'
            return {
                'message': responses['ask_phone'].format(name=message),
                'action': 'get_phone',
                'language': language,
                'next_step': 'get_phone'
            }
        
        elif step == 'get_phone':
            conversation['data']['phone'] = message
            conversation['step'] = 'get_date'
            return {
                'message': responses['ask_date'],
                'action': 'get_date',
                'language': language,
                'next_step': 'get_date'
            }
        
        elif step == 'get_date':
            if self._validate_date(message):
                conversation['data']['date'] = message
                conversation['step'] = 'get_time'
                return {
                    'message': responses['ask_time'],
                    'action': 'get_time',
                    'language': language,
                    'next_step': 'get_time'
                }
            else:
                return {
                    'message': "Invalid date format. Please use YYYY-MM-DD" if language == 'en' else 
                              "صيغة التاريخ غير صحيحة. الرجاء استخدام YYYY-MM-DD" if language == 'ar' else
                              "Format de date invalide. Veuillez utiliser AAAA-MM-JJ",
                    'action': 'invalid_date',
                    'language': language,
                    'next_step': 'get_date'
                }
        
        elif step == 'get_time':
            if self._validate_time(message):
                conversation['data']['time'] = message
                conversation['step'] = 'confirm'
                
                data = conversation['data']
                return {
                    'message': responses['confirm_booking'].format(
                        name=data['name'], 
                        phone=data['phone'], 
                        date=data['date'], 
                        time=data['time']
                    ),
                    'action': 'confirm_booking',
                    'language': language,
                    'next_step': 'confirmation',
                    'booking_data': data
                }
            else:
                return {
                    'message': "Invalid time format. Please use HH:MM" if language == 'en' else
                              "صيغة الوقت غير صحيحة. الرجاء استخدام HH:MM" if language == 'ar' else
                              "Format d'heure invalide. Veuillez utiliser HH:MM",
                    'action': 'invalid_time',
                    'language': language,
                    'next_step': 'get_time'
                }
        
        else:
            conversation['step'] = 'get_name'
            return {
                'message': responses['book_start'],
                'action': 'restart_booking',
                'language': language,
                'next_step': 'get_name'
            }
    
    def _validate_date(self, date_str: str) -> bool:
        try:
            datetime.strptime(date_str, '%Y-%m-%d')
            return True
        except ValueError:
            return False
    
    def _validate_time(self, time_str: str) -> bool:
        try:
            datetime.strptime(time_str, '%H:%M')
            return True
        except ValueError:
            return False

# Test the multilingual AI
if __name__ == "__main__":
    ai = MultilingualAIAgent()
    
    # Test in 3 languages
    test_messages = [
        ("hello", "test1"),
        ("I want to book appointment", "test1"),
        ("مرحبا", "test2"),
        ("اريد ان احجز موعد", "test2"),
        ("bonjour", "test3"),
        ("je voudrais prendre rendez-vous", "test3")
    ]
    
    for msg, user in test_messages:
        response = ai.process_message(msg, user)
        print(f"👤 [{response['language']}]: {msg}")
        print(f"🤖: {response['message']}")
        print("---" * 20)