import 'package:flutter/material.dart';
import 'ai_chat_page.dart';

class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  final List<Map<String, dynamic>> _doctors = [
    {
      'name': 'Dr. Sarah Ali',
      'specialty': 'Skin Care Specialist',
      'experience': '8 years',
      'image': 'assets/doctor1.png',
      'isAvailable': true,
    },
    {
      'name': 'Dr. Michael John',
      'specialty': 'Laser Treatment Expert',
      'experience': '10 years',
      'image': 'assets/doctor2.png',
      'isAvailable': true,
    },
    {
      'name': 'Dr. Lisa Wang',
      'specialty': 'Dermatologist',
      'experience': '6 years',
      'image': 'assets/doctor3.png',
      'isAvailable': false,
    },
    {
      'name': 'Dr. James Smith',
      'specialty': 'Fillers & Botox Specialist',
      'experience': '12 years',
      'image': 'assets/doctor4.png',
      'isAvailable': true,
    },
    {
      'name': 'Dr. Emily Brown',
      'specialty': 'Hair Treatment Expert',
      'experience': '9 years',
      'image': 'assets/doctor5.png',
      'isAvailable': true,
    },
    {
      'name': 'Dr. Robert Taylor',
      'specialty': 'Body Contouring Specialist',
      'experience': '11 years',
      'image': 'assets/doctor6.png',
      'isAvailable': false,
    },
    {
      'name': 'Dr. Sophia Martinez',
      'specialty': 'Chemical Peels Expert',
      'experience': '7 years',
      'image': 'assets/doctor7.png',
      'isAvailable': true,
    },
    {
      'name': 'Dr. David Kim',
      'specialty': 'Acne Treatment Specialist',
      'experience': '5 years',
      'image': 'assets/doctor8.png',
      'isAvailable': true,
    },
  ];

  String _selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEE9EF),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildFilterChips(),
            Expanded(child: _buildDoctorsList()),
          ],
        ),
      ),
    );
  }

  
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
            "Our Specialists",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Icon(Icons.more_vert, color: Colors.white),
        ],
      ),
    );
  }

 
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        height: 50,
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
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.search, color: Color(0xFF909090)),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search specialists...',
                  hintStyle: TextStyle(color: Color(0xFF909090)),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
            ),
            if (_searchController.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear, color: Color(0xFF909090)),
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
              ),
          ],
        ),
      ),
    );
  }

  
  Widget _buildFilterChips() {
    final filters = [
      'All', 
      'Available', 
      'Skin Care', 
      'Laser Treatment', 
      'Dermatologist',
      'Fillers & Botox',
      'Hair Treatment',
      'Body Contouring'
    ];
    
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                filter,
                style: TextStyle(
                  color: _selectedFilter == filter ? Colors.white : const Color(0xFFD04472),
                  fontWeight: FontWeight.w600,
                ),
              ),
              selected: _selectedFilter == filter,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFFD04472),
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: _selectedFilter == filter ? const Color(0xFFD04472) : const Color(0xFFF7B7C8),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  
  Widget _buildDoctorsList() {
    List<Map<String, dynamic>> filteredDoctors = _doctors.where((doctor) {
      final searchText = _searchController.text.toLowerCase();
      final matchesSearch = searchText.isEmpty ||
          doctor['name'].toLowerCase().contains(searchText) ||
          doctor['specialty'].toLowerCase().contains(searchText);
      
      final matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Available' && doctor['isAvailable']) ||
          doctor['specialty'] == _selectedFilter;
      
      return matchesSearch && matchesFilter;
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredDoctors.length,
      itemBuilder: (context, index) {
        final doctor = filteredDoctors[index];
        return _buildDoctorCard(doctor);
      },
    );
  }

  Widget _buildDoctorCard(Map<String, dynamic> doctor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AIChatPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xFFF7B7C8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person,
                color: const Color(0xFFD04472),
                size: 35,
              ),
            ),
            const SizedBox(width: 16),
            
            // Doctor Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        doctor['name'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: doctor['isAvailable'] 
                              ? const Color(0xFFF7B7C8)
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          doctor['isAvailable'] ? 'Available' : 'Busy',
                          style: TextStyle(
                            fontSize: 10,
                            color: doctor['isAvailable'] 
                                ? const Color(0xFFD04472)
                                : Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor['specialty'],
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF909090),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.work, color: Color(0xFFD04472), size: 16),
                      const SizedBox(width: 4),
                      Text(
                        doctor['experience'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Tap to book →',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}