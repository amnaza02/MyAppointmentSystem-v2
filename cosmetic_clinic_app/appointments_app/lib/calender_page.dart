import 'package:flutter/material.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime selectedDate = DateTime(2021, 1, 14);
  final int startRange = 14;
  final int endRange = 15;

  final List<Map<String, dynamic>> _activities = [
    {
      'time': '9:00 AM\n10:30 AM',
      'title': 'Deep Cleansing Facial',
      'location': 'Skin Care Room',
      'serviceType': 'Facial Care',
    },
    {
      'time': '11:00 AM\n12:30 PM',
      'title': 'Laser Hair Removal',
      'location': 'Laser Room',
      'serviceType': 'Hair Removal',
    },
    {
      'time': '2:00 PM\n3:30 PM',
      'title': 'Chemical Peel Session',
      'location': 'Treatment Room 2',
      'serviceType': 'Skin Treatment',
    },
    {
      'time': '4:00 PM\n5:00 PM',
      'title': 'Botox Consultation',
      'location': 'Consultation Room',
      'serviceType': 'Consultation',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEE9EF), 
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildCalendar(),
            const SizedBox(height: 10),
            _buildTodayActivitiesTitle(),
            Expanded(child: _buildActivityList()),
          ],
        ),
      ),
    );
  }

  
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: const BoxDecoration(
        color: Color(0xFFD04472), 
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          const Text(
            "JANUARY 2021",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: const [
              Icon(Icons.notifications_none, color: Colors.white),
              SizedBox(width: 15),
              Icon(Icons.search, color: Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  
  Widget _buildCalendar() {
    final List<int> dates = [
      30, 31, 1, 2, 3, 4, 5,
      6, 7, 8, 9, 10, 11, 12,
      13, 14, 15, 16, 17, 18, 19,
      20, 21, 22, 23, 24, 25, 26,
      27, 28, 29, 30, 31, 1, 2,
    ];

    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 20),
      margin: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CalendarLetter("S"),
              _CalendarLetter("M"),
              _CalendarLetter("T"),
              _CalendarLetter("W"),
              _CalendarLetter("T"),
              _CalendarLetter("F"),
              _CalendarLetter("S"),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 260,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
              ),
              itemCount: dates.length,
              itemBuilder: (context, index) {
                final date = dates[index];
                final bool isCurrentMonth = index >= 2 && index <= 32;

                final bool isRange =
                    date >= startRange &&
                    date <= endRange &&
                    isCurrentMonth;
                final bool isCircleDay =
                    date == 1 ||
                    date == 3 ||
                    date == 24 ||
                    date == 25 ||
                    date == 30;

                return Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isRange
                          ? const Color(0xFFF7B7C8) 
                          : Colors.transparent,
                      borderRadius: isRange
                          ? BorderRadius.circular(20)
                          : BorderRadius.circular(50),
                    ),
                    padding: isRange
                        ? const EdgeInsets.symmetric(horizontal: 18, vertical: 8)
                        : EdgeInsets.zero,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isCircleDay ? const Color(0xFFD04472) : Colors.transparent, // 🌸 وردي أساسي
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(7),
                      child: Text(
                        date.toString(),
                        style: TextStyle(
                          color: isRange 
                              ? const Color(0xFFD04472) 
                              : isCircleDay
                                  ? Colors.white 
                                  : const Color(0xFF333333),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  
  Widget _buildTodayActivitiesTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "TODAY   ${_activities.length} Appointments",
            style: const TextStyle(
              color: Color(0xFF333333),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const Text(
            "See all",
            style: TextStyle(
              color: Color(0xFF909090),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

 
  Widget _buildActivityList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _activities.length,
      itemBuilder: (context, index) {
        final activity = _activities[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // TIME
              SizedBox(
                width: 65,
                child: Text(
                  activity['time'],
                  style: const TextStyle(
                    color: Color(0xFFD04472),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),

              Container(
                width: 2,
                height: 45,
                color: const Color(0xFFF7B7C8),
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),

              // TITLE & LOCATION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity['title'],
                      style: const TextStyle(
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity['location'],
                      style: const TextStyle(
                        color: Color(0xFF909090),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getServiceTypeColor(activity['serviceType']),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        activity['serviceType'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF909090)),
            ],
          ),
        );
      },
    );
  }

  Color _getServiceTypeColor(String serviceType) {
    switch (serviceType) {
      case 'Facial Care':
        return const Color(0xFFD04472);
      case 'Hair Removal':
        return const Color(0xFFF7B7C8);
      case 'Skin Treatment':
        return const Color(0xFF333333);
      case 'Consultation':
        return const Color(0xFF909090);
      default:
        return const Color(0xFFD04472);
    }
  }
}

class _CalendarLetter extends StatelessWidget {
  final String letter;
  const _CalendarLetter(this.letter);

  @override
  Widget build(BuildContext context) {
    return Text(
      letter,
      style: const TextStyle(
        color: Color(0xFF333333),
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    );
  }
}