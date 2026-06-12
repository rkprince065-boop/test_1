import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TutorSetupScreen extends StatefulWidget {
  const TutorSetupScreen({super.key});

  @override
  State<TutorSetupScreen> createState() => _TutorSetupScreenState();
}

class _TutorSetupScreenState extends State<TutorSetupScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  List<String> teachingSubjects = [];
  
  Map<String, bool> availability = {
    "Monday": true,
    "Tuesday": true,
    "Wednesday": true,
    "Thursday": true,
    "Friday": true,
    "Saturday": false,
    "Sunday": false,
  };

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // 1. Fetch existing data from Firestore when screen loads
  Future<void> _loadProfileData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        
        setState(() {
          // Load Rate
          if (data.containsKey('hourlyRate')) {
            _rateController.text = data['hourlyRate'].toString();
          } else {
            _rateController.text = "40"; // Default
          }

          // Load Subjects
          if (data.containsKey('subjects')) {
            teachingSubjects = List<String>.from(data['subjects']);
          }

          // Load Availability
          if (data.containsKey('availability')) {
            final Map<String, dynamic> availData = data['availability'];
            for (var key in availability.keys) {
              if (availData.containsKey(key)) {
                availability[key] = availData[key] as bool;
              }
            }
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 2. Save new data back to Firestore
  Future<void> _saveProfileData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isSaving = true);

    try {
      // Use update() to specifically modify these fields without overwriting the whole document
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'hourlyRate': double.tryParse(_rateController.text) ?? 40.0,
        'subjects': teachingSubjects,
        // Save the first subject as a primary string for the Discovery Feed to easily read
        'subject': teachingSubjects.isNotEmpty ? teachingSubjects.first : 'General Tutoring',
        'availability': availability,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile preferences saved!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Return to dashboard
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _addSubject() {
    final text = _subjectController.text.trim();
    if (text.isNotEmpty && !teachingSubjects.contains(text)) {
      setState(() => teachingSubjects.add(text));
      _subjectController.clear();
    }
  }

  void _removeSubject(String subject) {
    setState(() => teachingSubjects.remove(subject));
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Profile Setup', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.green))
        : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Set Your Hourly Rate', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('This is the base amount students will see on your profile.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _rateController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
              decoration: InputDecoration(
                prefixText: '৳ ',
                prefixStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                suffixText: '/ hour',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 32),

            const Text('Subjects You Teach', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subjectController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Organic Chemistry',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onSubmitted: (_) => _addSubject(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _addSubject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    padding: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                )
              ],
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: teachingSubjects.map((subject) {
                return Chip(
                  label: Text(subject, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  backgroundColor: Colors.green.shade500,
                  deleteIconColor: Colors.white,
                  onDeleted: () => _removeSubject(subject),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            const Text('Weekly Availability', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Turn on the days you are open for bookings.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: availability.keys.map((day) {
                  return SwitchListTile(
                    title: Text(day, style: const TextStyle(fontWeight: FontWeight.w500)),
                    value: availability[day]!,
                    activeThumbColor: Colors.green.shade600,
                    onChanged: (bool value) {
                      setState(() => availability[day] = value);
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProfileData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Save Profile Settings', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}