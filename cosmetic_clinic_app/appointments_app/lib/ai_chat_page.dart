import 'package:flutter/material.dart';
import 'api_service.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isRecording = false;
  bool _isLoading = false;
  bool _serverConnected = false;

  @override
  void initState() {
    super.initState();
    _checkServerConnection();
  }

  void _checkServerConnection() async {
    try {
      final health = await ApiService.healthCheck(); // Map<String, dynamic>
      bool isHealthy = health['connected'] == true;
      setState(() {
        _serverConnected = isHealthy;
      });
    } catch (e) {
      setState(() {
        _serverConnected = false;
      });
    }
  }

  void _handleSubmitted(String text) {
    if (text.trim().isEmpty) return;

    _textController.clear();

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });

    if (!_serverConnected) {
      setState(() {
        _messages.add(ChatMessage(
          text:
              "❌ Server is not connected. Please make sure the server is running on http://localhost:8001\n\nError: Cannot connect to appointment server",
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      return;
    }

    _processAIResponse(text);
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
    });

    if (_isRecording) {
      _simulateVoiceRecording();
    }
  }

  void _simulateVoiceRecording() {
    Future.delayed(const Duration(seconds: 2), () {
      if (_isRecording) {
        setState(() {
          _isRecording = false;
        });
        _handleSubmitted(
            "I'd like to book an appointment for tomorrow morning");
      }
    });
  }

  Future<void> _processAIResponse(String userMessage) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final appointmentDetails = _extractAppointmentDetails(userMessage);

      if (appointmentDetails != null) {
        final newAppointment = await ApiService.createAppointment(
          summary: appointmentDetails['service'] ?? 'Beauty Appointment',
          date: appointmentDetails['date'] ?? _getDefaultDate(),
          startTime: appointmentDetails['time'] ?? '10:00',
          endTime: appointmentDetails['endTime'] ?? '11:00',
          customerName: appointmentDetails['name'] ?? 'Customer',
          customerPhone: appointmentDetails['phone'] ?? '',
        );

        setState(() {
          _messages.add(ChatMessage(
            text:
                "✅ Appointment booked successfully!\n\n📅 Service: ${newAppointment.summary}\n📅 Date: ${newAppointment.date}\n⏰ Time: ${newAppointment.startTime}\n👤 Customer: ${newAppointment.customerName}\n📞 Phone: ${newAppointment.customerPhone}\n\nYour appointment has been added to Google Calendar! 🗓️",
            isUser: false,
            timestamp: DateTime.now(),
          ));
          _isLoading = false;
        });
      } else {
        final response = _generateResponse(userMessage);
        setState(() {
          _messages.add(ChatMessage(
            text: response,
            isUser: false,
            timestamp: DateTime.now(),
          ));
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text:
              "❌ Sorry, I couldn't process your request. Error: $e\n\nPlease make sure:\n1. Server is running on http://localhost:8001\n2. Google Calendar API is configured\n3. Internet connection is available",
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    }

    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Map<String, String>? _extractAppointmentDetails(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('book') ||
        lowerMessage.contains('appointment') ||
        lowerMessage.contains('schedule') ||
        lowerMessage.contains('reserve')) {
      final nameMatch =
          RegExp(r'(?:my name is|i am|name is|call me) ([A-Za-z ]+)')
              .firstMatch(message);
      final name = nameMatch?.group(1)?.trim();

      final phoneMatch = RegExp(r'(\d{10})').firstMatch(message);
      final phone = phoneMatch?.group(1);

      final dateMatch = RegExp(r'(\d{4}-\d{2}-\d{2})').firstMatch(message);
      String? date = dateMatch?.group(1);

      if (date == null) {
        if (lowerMessage.contains('tomorrow')) {
          date = _getDefaultDate(1);
        } else if (lowerMessage.contains('today')) {
          date = _getDefaultDate(0);
        }
      }

      final timeMatch = RegExp(r'(\d{1,2}:\d{2})').firstMatch(message);
      String? time = timeMatch?.group(1);

      if (time == null) {
        if (lowerMessage.contains('morning')) time = '09:00';
        if (lowerMessage.contains('afternoon')) time = '14:00';
        if (lowerMessage.contains('evening')) time = '17:00';
      }

      String service = 'Beauty Service';
      if (lowerMessage.contains('hair')) service = 'Hair Styling';
      if (lowerMessage.contains('skin') || lowerMessage.contains('facial')) {
        service = 'Skin Care';
      }
      if (lowerMessage.contains('nails') || lowerMessage.contains('manicure')) {
        service = 'Nail Service';
      }
      if (lowerMessage.contains('massage')) service = 'Massage';
      if (lowerMessage.contains('laser')) service = 'Laser Treatment';
      if (lowerMessage.contains('makeup')) service = 'Makeup Service';

      return {
        'name': name ?? 'Customer',
        'phone': phone ?? '',
        'date': date ?? _getDefaultDate(1),
        'time': time ?? '10:00',
        'endTime': _calculateEndTime(time ?? '10:00'),
        'service': service,
      };
    }
    return null;
  }

  String _getDefaultDate([int daysToAdd = 1]) {
    final now = DateTime.now();
    final nextDay = now.add(Duration(days: daysToAdd));
    return "${nextDay.year}-${nextDay.month.toString().padLeft(2, '0')}-${nextDay.day.toString().padLeft(2, '0')}";
  }

  String _calculateEndTime(String startTime) {
    final timeParts = startTime.split(':');
    final hour = int.parse(timeParts[0]);
    final newHour = (hour + 1) % 24;
    return '${newHour.toString().padLeft(2, '0')}:${timeParts[1]}';
  }

  String _generateResponse(String userMessage) {
    final message = userMessage.toLowerCase();

    if (message.contains('hello') || message.contains('hi')) {
      return 'Hello! I\'m your AI appointment assistant. How can I help you with your booking today?';
    } else if (message.contains('appointment') ||
        message.contains('book') ||
        message.contains('schedule')) {
      return 'I can help you book an appointment! Please provide:\n\n• Your name\n• Phone number\n• Preferred date (YYYY-MM-DD)\n• Preferred time\n• Service required\n\nOr just tell me: "I want to book [service] for [date] at [time]"';
    } else if (message.contains('service') || message.contains('option')) {
      return 'We offer various beauty services:\n\n💇 Hair Styling\n💆 Skin Care & Facials\n💅 Nail Services\n🧖 Massage Therapy\n👁️ Laser Treatments\n💄 Makeup Services\n\nWhich service are you interested in?';
    } else if (message.contains('time') ||
        message.contains('slot') ||
        message.contains('available')) {
      return 'Available time slots are: 9:00 AM, 11:00 AM, 2:00 PM, and 4:00 PM. Which works best for you?';
    } else if (message.contains('cancel') || message.contains('reschedule')) {
      return 'I can help you cancel or reschedule your appointment. Please provide your booking details.';
    } else if (message.contains('thank')) {
      return 'You\'re welcome! Is there anything else I can help you with?';
    } else if (message.contains('test') || message.contains('connection')) {
      return _serverConnected
          ? '✅ Server connection is working perfectly! You can book appointments now.'
          : '❌ Server is not connected. Please make sure the server is running on http://localhost:8001';
    } else {
      return 'Thank you for your message! I can help you with:\n• Booking new appointments\n• Rescheduling\n• Canceling appointments\n• Checking available slots\n• Service info\n\nHow can I assist you today?';
    }
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
    });
  }

  void _retryConnection() {
    _checkServerConnection();
    setState(() {
      _messages.add(ChatMessage(
        text: "🔄 Checking server connection...",
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEE9EF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'AI Appointment Assistant',
          style: TextStyle(
            color: Color(0xFF333333),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFD04472)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _serverConnected ? Icons.cloud_done : Icons.cloud_off,
              color: _serverConnected ? Colors.green : Colors.red,
            ),
            onPressed: _retryConnection,
            tooltip: _serverConnected ? 'Server Connected' : 'Server Disconnected',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFD04472)),
            onPressed: _clearChat,
            tooltip: 'Clear Chat',
          ),
        ],
        elevation: 0,
      ),
      body: Column(
        children: [
          if (!_serverConnected)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.orange.withAlpha(25),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Server not connected. Appointments will not work.',
                      style: TextStyle(
                        color: Colors.orange[700],
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _retryConnection,
                    child: Text(
                      'RETRY',
                      style: TextStyle(
                        color: Colors.orange[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 64,
                          color: _serverConnected
                              ? const Color(0xFFF7B7C8)
                              : Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _serverConnected
                              ? 'Hello! I\'m your AI appointment assistant.\nHow can I help you with booking today?'
                              : 'Server is not connected.\nPlease make sure the server is running.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF909090),
                            fontSize: 16,
                          ),
                        ),
                        if (!_serverConnected) ...[
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Check Connection'),
                            onPressed: _retryConnection,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD04472),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : Stack(
                    children: [
                      ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          return ChatBubble(
                            message: _messages[index],
                          );
                        },
                      ),
                      if (_isLoading)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            color: const Color.fromRGBO(255, 255, 255, 204),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(Color(0xFFD04472)),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Booking your appointment...',
                                  style: TextStyle(
                                    color: const Color(0xFFD04472),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: _isRecording ? const Color(0xFFD04472) : const Color(0xFFF7B7C8),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isRecording ? Icons.stop : Icons.mic,
                      color: Colors.white,
                    ),
                    onPressed: _toggleRecording,
                    tooltip: _isRecording ? 'Stop Recording' : 'Start Voice Recording',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE9EF),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFF7B7C8)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _textController,
                            decoration: const InputDecoration(
                              hintText: 'Type your message here...',
                              hintStyle: TextStyle(color: Color(0xFF909090)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            onSubmitted: _handleSubmitted,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.attach_file, color: Color(0xFFD04472)),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFD04472), Color(0xFFF7B7C8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () => _handleSubmitted(_textController.text),
                  ),
                ),
              ],
            ),
          ),
          if (_isRecording)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: const Color.fromRGBO(208, 68, 114, 25),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic, color: Color(0xFFD04472), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Recording... Speak now',
                    style: TextStyle(
                      color: const Color(0xFFD04472),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD04472),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser)
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF7B7C8),
              ),
              child: const Icon(
                Icons.calendar_today,
                color: Colors.white,
                size: 18,
              ),
            ),
          if (!message.isUser) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser ? const Color(0xFFD04472) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(12),
                  topRight: const Radius.circular(12),
                  bottomLeft:
                      message.isUser ? const Radius.circular(12) : const Radius.circular(0),
                  bottomRight:
                      message.isUser ? const Radius.circular(0) : const Radius.circular(12),
                ),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2,
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: message.isUser ? Colors.white : const Color(0xFF333333),
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
