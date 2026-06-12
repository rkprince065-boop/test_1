import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../core/providers/user_provider.dart';

class BookingSheet extends StatefulWidget {
  final String tutorName;
  final double hourlyRate;
  final String tutorId;

  const BookingSheet({
    super.key,
    required this.tutorName,
    required this.hourlyRate,
    required this.tutorId,
  });

  @override
  State<BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<BookingSheet> {
  DateTime selectedDate = DateTime.now().add(
    const Duration(days: 1),
  ); // Default to tomorrow
  String? selectedTimeSlot;

  // Static list of mock available slots for the tutor
  final List<String> timeSlots = [
    '09:00 AM - 10:00 AM',
    '11:00 AM - 12:00 PM',
    '02:00 PM - 03:00 PM',
    '04:00 PM - 05:00 PM',
    '07:00 PM - 08:00 PM',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Wrap content height snuggly
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Drag Handle indicator
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Schedule with ${widget.tutorName}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // 1. Horizontal Quick Date Picker Bar
          const Text(
            'Select Date',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 75,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7, // Allow booking up to a week in advance
              itemBuilder: (context, index) {
                final date = DateTime.now().add(Duration(days: index + 1));
                final isSelected = date.day == selectedDate.day;

                // Formatter short strings
                final daysOfWeek = [
                  'Sun',
                  'Mon',
                  'Tue',
                  'Wed',
                  'Thu',
                  'Fri',
                  'Sat',
                ];
                final months = [
                  'Jan',
                  'Feb',
                  'Mar',
                  'Apr',
                  'May',
                  'Jun',
                  'Jul',
                  'Aug',
                  'Sep',
                  'Oct',
                  'Nov',
                  'Dec',
                ];

                return GestureDetector(
                  onTap: () => setState(() => selectedDate = date),
                  child: Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.blue.shade600
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Colors.blue.shade600
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          daysOfWeek[date.weekday % 7],
                          style: TextStyle(
                            color: isSelected ? Colors.white70 : Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          date.day.toString(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // 2. Vertical Grid List of Time Slots
          const Text(
            'Available Slots (1 Hour Session)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: timeSlots.map((slot) {
              final isSelected = selectedTimeSlot == slot;
              return ChoiceChip(
                label: Text(slot),
                selected: isSelected,
                onSelected: (bool selected) {
                  setState(() {
                    selectedTimeSlot = selected ? slot : null;
                  });
                },
                selectedColor: Colors.blue.shade50,
                checkmarkColor: Colors.blue.shade700,
                side: BorderSide(
                  color: isSelected
                      ? Colors.blue.shade600
                      : Colors.grey.shade300,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.blue.shade700 : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // 3. Confirm Booking CTA button
          ElevatedButton(
            onPressed: selectedTimeSlot == null
                ? null
                : () async {
                    // 1. Get the current logged-in student's ID and Name
                    final currentUserId =
                        FirebaseAuth.instance.currentUser?.uid;
                    final currentUserName = Provider.of<UserProvider>(
                      context,
                      listen: false,
                    ).name;

                    if (currentUserId == null) return;

                    try {
                      // 2. Write the booking request to Firestore
                      // Inside the onPressed of booking_sheet.dart
                      await FirebaseFirestore.instance.collection('bookings').add({
                        'studentId': currentUserId,
                        'studentName': currentUserName ?? 'Unknown Student',
                        'tutorId': widget
                            .tutorId, // 👈 CHANGED: Replace 'test_tutor_id_123' with this!
                        'tutorName': widget.tutorName,
                        'subject': 'General Tutoring',
                        'date': selectedDate.toIso8601String(),
                        'timeSlot': selectedTimeSlot,
                        'price': widget.hourlyRate,
                        'status': 'pending',
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      if (mounted) {
                        Navigator.pop(context); // Close bottom sheet
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.green.shade600,
                            content: Text(
                              'Request sent to ${widget.tutorName}!',
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to send request: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              disabledBackgroundColor: Colors.grey.shade200,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              selectedTimeSlot == null
                  ? 'Select a Time Slot'
                  : 'Confirm & Proceed (৳${widget.hourlyRate.toStringAsFixed(0)})',
              style: TextStyle(
                color: selectedTimeSlot == null
                    ? Colors.grey.shade500
                    : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
