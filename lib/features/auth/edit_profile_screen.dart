import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  
  // Premium Colors
  final Color _bgColor = const Color(0xFFF8F9FA);
  final Color _primaryDark = const Color(0xFF0F172A);
  final Color _accentBlue = const Color(0xFF2563EB);
  
  // State Variables
  bool _isLoading = true;
  bool _isSaving = false;
  String _userRole = 'student'; // Defaults to student for safety
  String? _base64Image;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  
  // Tutor Only Controllers
  final TextEditingController _hourlyRateController = TextEditingController();
  final TextEditingController _subjectsController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _availableDaysController = TextEditingController();
  final TextEditingController _availableTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  // 1. Fetch Existing Data
  Future<void> _loadCurrentProfile() async {
    if (currentUser == null) return;
    
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        
        setState(() {
          _userRole = data['role'] ?? 'student';
          _base64Image = data['profileImageBase64'];
          
          _nameController.text = data['name'] ?? '';
          _bioController.text = data['bio'] ?? '';
          
          // Only populate if they exist (prevents null errors)
          if (_userRole == 'tutor') {
            _hourlyRateController.text = data['hourlyRate']?.toString() ?? '';
            _subjectsController.text = data['subject'] ?? '';
            _experienceController.text = data['experience'] ?? '';
            _educationController.text = data['education'] ?? '';
            _availableDaysController.text = data['availableDays'] ?? '';
            _availableTimeController.text = data['availableTime'] ?? '';
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 2. Pick Image and Convert to Base64
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // Compress heavily so the Base64 string doesn't get too large for Firestore!
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 30, maxWidth: 400);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final base64String = base64Encode(bytes);
      
      setState(() {
        _base64Image = base64String;
      });
    }
  }

  // 3. Save Data to Firestore
  Future<void> _saveProfile() async {
    if (currentUser == null) return;
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name cannot be empty')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Base data that EVERYONE gets
      Map<String, dynamic> updateData = {
        'name': _nameController.text.trim(),
        'bio': _bioController.text.trim(),
        if (_base64Image != null) 'profileImageBase64': _base64Image,
      };

      // Extra data ONLY for tutors
      if (_userRole == 'tutor') {
        updateData.addAll({
          'hourlyRate': double.tryParse(_hourlyRateController.text.trim()) ?? 0,
          'subject': _subjectsController.text.trim(),
          'experience': _experienceController.text.trim(),
          'education': _educationController.text.trim(),
          'availableDays': _availableDaysController.text.trim(),
          'availableTime': _availableTimeController.text.trim(),
        });
      }

      await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).update(updateData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved successfully! ✅'), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Go back to dashboard after saving

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _hourlyRateController.dispose();
    _subjectsController.dispose();
    _experienceController.dispose();
    _educationController.dispose();
    _availableDaysController.dispose();
    _availableTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bgColor,
        foregroundColor: _primaryDark,
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // 📸 AVATAR PICKER
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(color: _accentBlue.withOpacity(0.1), shape: BoxShape.circle),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: (_base64Image != null && _base64Image!.isNotEmpty)
                              ? Image.memory(base64Decode(_base64Image!), fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => Icon(Icons.person, color: _accentBlue, size: 50))
                              : Icon(Icons.person, color: _accentBlue, size: 50),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: _accentBlue, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 📝 UNIVERSAL FIELDS (Seen by Everyone)
                _buildTextField(_nameController, 'Full Name'),
                const SizedBox(height: 16),
                _buildTextField(_bioController, 'Bio', maxLines: 3),
                const SizedBox(height: 16),

                // 🎓 TUTOR ONLY FIELDS
                if (_userRole == 'tutor') ...[
                  _buildTextField(_hourlyRateController, 'Hourly Rate (৳)', isNumber: true),
                  const SizedBox(height: 16),
                  _buildTextField(_subjectsController, 'Subjects (comma separated)'),
                  const SizedBox(height: 16),
                  _buildTextField(_experienceController, 'Experience (e.g., 3 years)'),
                  const SizedBox(height: 16),
                  _buildTextField(_educationController, 'Education'),
                  const SizedBox(height: 16),
                  _buildTextField(_availableDaysController, 'Available Days'),
                  const SizedBox(height: 16),
                  _buildTextField(_availableTimeController, 'Available Time (e.g., 9AM - 5PM)'),
                  const SizedBox(height: 24),
                ],

                const SizedBox(height: 16),

                // 💾 SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: _isSaving 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Profile Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
    );
  }

  // Helper method for clean, modern text fields
  Widget _buildTextField(TextEditingController controller, String label, {int maxLines = 1, bool isNumber = false}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _accentBlue, width: 2),
        ),
      ),
    );
  }
}