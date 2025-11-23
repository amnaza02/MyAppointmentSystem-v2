// home_page.dart
import 'package:flutter/material.dart';
import 'ai_chat_page.dart';
import 'calender_page.dart';
import 'doctors_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _showServiceDetails(BuildContext context, String serviceName, String description, IconData icon) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7B7C8),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: const Color(0xFFD04472), size: 40),
                ),
                const SizedBox(height: 16),
                
                Text(
                  serviceName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 12),
                
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                
                _buildServiceInfo(' Duration', '60-90 min'),
                const SizedBox(height: 8),
                _buildServiceInfo(' Price', 'Starting from \$50'),
                const SizedBox(height: 8),
                _buildServiceInfo(' Type', 'Beauty & Care'),
                const SizedBox(height: 24),
                
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFD04472),
                          side: const BorderSide(color: Color(0xFFD04472)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                         
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AIChatPage()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD04472),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Book Now'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceInfo(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF333333),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEE9EF), 
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                
                _buildServicesGrid(context),
                const SizedBox(height: 24),
                
                _buildUpcomingAppointments(),
                const SizedBox(height: 16),
                
                _buildAvailableServices(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD04472), Color(0xFFF7B7C8)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 20,
            top: 20,
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white24,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Book Your Desired\nAppointment',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Book Now',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD04472), 
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesGrid(BuildContext context) {
    final services = [
      {'icon': Icons.people, 'title': 'Doctors', 'color': const Color(0xFFD04472)},
      {'icon': Icons.calendar_today, 'title': 'Appointments', 'color': const Color(0xFFD04472)},
      {'icon': Icons.chat, 'title': 'AI Chat', 'color': const Color(0xFFD04472)},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        final color = service['color'] as Color;
        
        return GestureDetector(
          onTap: () {
            if (service['title'] == 'AI Chat') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AIChatPage()),
              );
            } else if (service['title'] == 'Appointments') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalendarPage()),
              );
            } else if (service['title'] == 'Doctors') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DoctorsPage()),
              );
            }
          },
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7B7C8),
                  shape: BoxShape.circle,
                ),
                child: Icon(service['icon'] as IconData, color: color, size: 28),
              ),
              const SizedBox(height: 8),
              Text(
                service['title'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUpcomingAppointments() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upcoming Appointments',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7B7C8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Color(0xFFD04472)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dr. Ahmed Mohamed',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Today - 2:00 PM',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7B7C8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Confirmed',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFD04472),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvailableServices(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Services',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildServiceCard(
                context,
                'Deep Cleansing', 
                'Deep skin cleansing to remove impurities and toxins, restoring skin radiance', 
                Icons.clean_hands
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Chemical Peels', 
                'Chemical exfoliation to improve skin texture and remove dead cells', 
                Icons.science
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Acne Treatment', 
                'Specialized treatments for acne and pimples using latest technologies', 
                Icons.healing
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Laser Treatments', 
                'Laser sessions for pigmentation treatment and skin texture improvement', 
                Icons.flash_on
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Fillers & Botox', 
                'Fillers and Botox injections for wrinkle reduction and facial enhancement', 
                Icons.face
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Body Contouring', 
                'Body sculpting and localized fat removal using advanced technologies', 
                Icons.self_improvement
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildServiceCard(
                context,
                'Hair Treatment', 
                'Hair loss treatments and hair thickening using PRP and mesotherapy', 
                Icons.face_retouching_natural
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Laser Hair Removal', 
                'Permanent hair removal using laser technology for all body areas', 
                Icons.light_mode
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Skin Rejuvenation', 
                'Skin rejuvenation treatments for hydration and elasticity improvement', 
                Icons.auto_awesome
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Nose & Lips', 
                'Non-surgical nose and lip enhancement procedures', 
                Icons.face_3
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Cellulite Treatment', 
                'Cellulite treatment and skin appearance improvement using latest devices', 
                Icons.water_drop
              ),
              const SizedBox(width: 12),
              _buildServiceCard(
                context,
                'Beauty Consultation', 
                'Specialized beauty consultations and skin assessment programs', 
                Icons.medical_information
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard(BuildContext context, String name, String description, IconData icon) {
    return GestureDetector(
      onTap: () {
        _showServiceDetails(context, name, description, icon);
      },
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFF7B7C8),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFFD04472), size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description.length > 50 ? '${description.substring(0, 50)}...' : description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}