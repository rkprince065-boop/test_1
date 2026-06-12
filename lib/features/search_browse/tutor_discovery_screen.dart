import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import 'tutor_profile_screen.dart';
import '../bookings/booking_history_screen.dart';
import '../auth/edit_profile_screen.dart';
import '../../core/widgets/shimmer_tutor_card.dart';
import '../auth/auth_gate.dart';

class TutorModel {
  final String id;
  final String name;
  final String subject;
  final double rating;
  final double hourlyRate;
  final String imageUrl;

  TutorModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.rating,
    required this.hourlyRate,
    required this.imageUrl,
  });
}

class TutorDiscoveryScreen extends StatefulWidget {
  const TutorDiscoveryScreen({super.key});

  @override
  State<TutorDiscoveryScreen> createState() => _TutorDiscoveryScreenState();
}

class _TutorDiscoveryScreenState extends State<TutorDiscoveryScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // UI Theme (from premium version)
  final Color _bgColor = const Color(0xFFF8F9FA);
  final Color _primaryDark = const Color(0xFF0F172A);
  final Color _accentBlue = const Color(0xFF2563EB);

  // Filters
  String _searchQuery = '';
  String _selectedSubject = 'All';
  double _maxPrice = 2000.0;

  final List<String> _subjects = [
    'All',
    'Mathematics',
    'Computer Science',
    'Physics',
    'English',
  ];

  // ================= MENU =================
  void _showMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.history, color: _accentBlue),
              title: const Text("Booking History"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookingHistoryScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.person, color: _accentBlue),
              title: const Text("Edit Profile"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const AuthGate()),
                  (route) => false, // This false destroys all previous screens
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        title: Text(
          "Find Tutors",
          style: TextStyle(color: _primaryDark, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.menu, color: _primaryDark),
            onPressed: _showMenu,
          ),
        ],
      ),

      body: Column(
        children: [
          // ================= SEARCH =================
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: "Search tutors...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // ================= PRICE SLIDER (RESTORED) =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Max Price: ৳${_maxPrice.toInt()}"),
                Slider(
                  value: _maxPrice,
                  min: 500,
                  max: 5000,
                  divisions: 9,
                  onChanged: (v) => setState(() => _maxPrice = v),
                ),
              ],
            ),
          ),

          // ================= SUBJECT FILTER =================
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _subjects.length,
              itemBuilder: (context, i) {
                final s = _subjects[i];
                final selected = _selectedSubject == s;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(s),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedSubject = s),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // ================= TUTOR LIST =================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'tutor')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return ListView.builder(
                    itemCount: 4,
                    itemBuilder: (_, __) => const ShimmerTutorCard(),
                  );
                }

                List<TutorModel> tutors = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  return TutorModel(
                    id: doc.id,
                    name: data['name'] ?? 'Unknown',
                    subject: data['subject'] ?? 'General',
                    rating: (data['rating'] ?? 4.5).toDouble(),
                    hourlyRate: (data['hourlyRate'] ?? 500).toDouble(),
                    imageUrl:
                        data['imageUrl'] ??
                        'https://i.pravatar.cc/150?u=${doc.id}',
                  );
                }).toList();

                // FILTERS
                final filtered = tutors.where((t) {
                  final matchSearch = t.name.toLowerCase().contains(
                    _searchQuery,
                  );
                  final matchSubject = _selectedSubject == 'All'
                      ? true
                      : t.subject == _selectedSubject;
                  final matchPrice = t.hourlyRate <= _maxPrice;

                  return matchSearch && matchSubject && matchPrice;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No tutors found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final t = filtered[i];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Hero(
                            tag: 'tutor_${t.id}',
                            child: CircleAvatar(
                              radius: 28,
                              backgroundImage: NetworkImage(t.imageUrl),
                            ),
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(t.subject),
                                RatingBarIndicator(
                                  rating: t.rating,
                                  itemBuilder: (_, __) => const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                  ),
                                  itemSize: 16,
                                ),
                              ],
                            ),
                          ),

                          Column(
                            children: [
                              Text(
                                "৳${t.hourlyRate.toInt()}",
                                style: TextStyle(
                                  color: _accentBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TutorProfileScreen(tutor: t),
                                    ),
                                  );
                                },
                                child: const Text("View"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
