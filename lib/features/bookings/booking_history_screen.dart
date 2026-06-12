import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../classroom/video_call_screen.dart';
import '../chat/chat_room_screen.dart';
import '../reviews/review_bottom_sheet.dart';
import '../../core/widgets/shimmer_skeletons.dart';

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the current logged-in student's ID
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
          title: const Text(
            'My Lessons',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Pending'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: currentUserId == null
            ? const Center(child: Text("Please log in to see your history."))
            : StreamBuilder<QuerySnapshot>(
                // Query Firestore for bookings ONLY belonging to this specific student
                stream: FirebaseFirestore.instance
                    .collection('bookings')
                    .where('studentId', isEqualTo: currentUserId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    // Return a list of 4 fake booking cards
                    return ListView.builder(
                      itemCount: 4,
                      itemBuilder: (context, index) =>
                          const ShimmerBookingCard(),
                    );
                  }
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text("Something went wrong loading your history."),
                    );
                  }

                  final allBookings = snapshot.data?.docs ?? [];

                  // Filter the raw Firestore data into our three specific tab categories
                  final upcoming = allBookings
                      .where((doc) => doc['status'] == 'accepted')
                      .toList();
                  final pending = allBookings
                      .where((doc) => doc['status'] == 'pending')
                      .toList();
                  final completed = allBookings
                      .where(
                        (doc) =>
                            doc['status'] == 'completed' ||
                            doc['status'] == 'declined',
                      )
                      .toList();

                  return TabBarView(
                    children: [
                      _buildBookingList(upcoming, context),
                      _buildBookingList(pending, context),
                      _buildBookingList(completed, context),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildBookingList(
    List<QueryDocumentSnapshot> docs,
    BuildContext context,
  ) {
    if (docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'No sessions found here',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: docs.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final booking = docs[index].data() as Map<String, dynamic>;
        final status = booking['status'] ?? 'pending';

        // Safely format the date string
        DateTime dateObj;
        try {
          dateObj = DateTime.parse(booking['date']);
        } catch (e) {
          dateObj = DateTime.now(); // Fallback if parsing fails
        }
        final dateString = "${dateObj.month}/${dateObj.day}/${dateObj.year}";

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.blue.shade50,
                      child: const Icon(Icons.person, color: Colors.blue),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking['tutorName'] ?? 'Tutor',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            booking['subject'] ?? 'Subject',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_month_outlined,
                                size: 14,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                dateString,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                booking['timeSlot'] ?? '',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Divider(height: 1),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '৳${booking['price']?.toStringAsFixed(0) ?? '0'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    _buildActionButton(
                      context,
                      status,
                      docs[index].id,
                      booking,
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

  // 👇 CHANGED: Added 'String docId' to the parameters
  Widget _buildActionButton(
    BuildContext context,
    String status,
    String docId,
    Map<String, dynamic> booking,
  ) {
    if (status == 'accepted') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.blue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatRoomScreen(
                    bookingId: docId,
                    otherPersonName: booking['tutorName'] ?? 'Tutor',
                  ),
                ),
              );
            },
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VideoCallScreen(channelName: docId),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Enter Class',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    } else if (status == 'pending') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Awaiting Tutor',
          style: TextStyle(
            color: Colors.amber.shade800,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    } else if (status == 'declined') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Declined',
          style: TextStyle(
            color: Colors.red.shade800,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    } else {
      final bool isReviewed = booking['isReviewed'] == true;

      if (status == 'completed' && !isReviewed) {
        return ElevatedButton.icon(
          icon: const Icon(Icons.star_outline),
          label: const Text('Leave Review'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber.shade100,
            foregroundColor: Colors.amber.shade900,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => ReviewBottomSheet(
                tutorId: booking['tutorId'],
                bookingId: docId,
              ),
            );
          },
        );
      }

      // If already reviewed
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Reviewed',
          style: TextStyle(
            color: Colors.green.shade800,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }
  }
}
