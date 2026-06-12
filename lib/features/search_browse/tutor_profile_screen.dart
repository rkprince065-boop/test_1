import 'package:flutter/material.dart';
import 'tutor_discovery_screen.dart'; // To access the TutorMockData model
import '../bookings/booking_sheet.dart';
import '../chat/chat_room_screen.dart';


class TutorProfileScreen extends StatelessWidget {
  final TutorModel tutor;

  const TutorProfileScreen({super.key, required this.tutor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Tutor Profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Profile Summary Card
            Container(
              padding: const EdgeInsets.all(24.0),
              color: Colors.grey.shade50,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundImage: NetworkImage(tutor.imageUrl),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tutor.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tutor.subject,
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${tutor.rating} (48 reviews)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // NEW: Quick messaging routing execution hook button element block
                  IconButton(
                    icon: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: Colors.blue.shade600,
                      size: 26,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatRoomScreen(
                            bookingId: tutor.id,
                            otherPersonName: tutor.name,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // 2. Pricing & Quick Stats Bar
            Padding(
              padding: const EdgeInsets.all(24.0),
              key: const Key('stats_bar'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                      'Rate',
                      '৳${tutor.hourlyRate.toStringAsFixed(0)}/hr',
                      Icons.account_balance_wallet_outlined,
                  ),
                  Container(color: Colors.grey.shade300, width: 1, height: 40),
                  _buildStatItem(
                    'Experience',
                    '5+ Years',
                    Icons.history_edu_outlined,
                  ),
                  Container(color: Colors.grey.shade300, width: 1, height: 40),
                  _buildStatItem(
                    'Availability',
                    'Online',
                    Icons.videocam_outlined,
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // 3. Biography Section
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About Me',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Hello! I am dedicated to helping students unlock their true potential. My teaching style is interactive, practical, and tailored entirely to your pace. We will focus on breaking down complex problems into clear, manageable steps.',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // 4. Qualifications Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Education & Certifications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildQualificationItem(
                    'M.Sc. in Structural Domain Sciences',
                    'University of Engineering',
                  ),
                  _buildQualificationItem(
                    'Certified Online Educator Certification',
                    'Global Teaching Alliance',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // 5. Bottom Sticky CTA Booking Panel
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () {
              // Show the dynamic scheduling window modal view sliding gracefully from bottom screen bounds
              showModalBottomSheet(
                context: context,
                isScrollControlled:
                    true, // Allows sheet to scale height smoothly
                backgroundColor: Colors.transparent,
                builder: (context) => BookingSheet(
                  tutorName: tutor.name,
                  hourlyRate: tutor.hourlyRate,
                  tutorId: tutor.id,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Book a Lesson',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildQualificationItem(String title, String institution) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_rounded,
            color: Colors.green.shade600,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  institution,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
