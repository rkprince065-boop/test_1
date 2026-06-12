import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../auth/auth_gate.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  // 1. Mark onboarding as complete in the phone's local storage
  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showHome', true); // Remember they saw this!

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthGate()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(bottom: 80),
        child: PageView(
          controller: _controller,
          onPageChanged: (index) {
            setState(() => isLastPage = index == 2);
          },
          children: const [
            _BuildPage(
              icon: Icons.search,
              color: Colors.blue,
              title: 'Find the Perfect Tutor',
              subtitle: 'Search by subject, price, and rating to find the perfect match for your learning style.',
            ),
            _BuildPage(
              icon: Icons.video_camera_front,
              color: Colors.green,
              title: 'Learn from Anywhere',
              subtitle: 'Join high-quality live video classes directly inside the app. No external links required.',
            ),
            _BuildPage(
              icon: Icons.security,
              color: Colors.pink,
              title: 'Secure Payments',
              subtitle: 'Pay effortlessly using bKash or Cards. Tutors get paid safely and on time.',
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 80,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Skip Button
            TextButton(
              onPressed: () => _controller.jumpToPage(2),
              child: const Text('SKIP', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            
            // The Animated Dots
            SmoothPageIndicator(
              controller: _controller,
              count: 3,
              effect: ExpandingDotsEffect(
                activeDotColor: Colors.blue.shade600,
                dotColor: Colors.grey.shade300,
                dotHeight: 8,
                dotWidth: 8,
              ),
            ),
            
            // Next / Done Button
            TextButton(
              onPressed: () {
                if (isLastPage) {
                  _completeOnboarding();
                } else {
                  _controller.nextPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                }
              },
              child: Text(isLastPage ? 'DONE' : 'NEXT', 
                style: TextStyle(color: Colors.blue.shade600, fontWeight: FontWeight.bold, fontSize: 16)
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// A simple widget to draw each page
class _BuildPage extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _BuildPage({required this.icon, required this.color, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            radius: 80,
            child: Icon(icon, size: 80, color: color),
          ),
          const SizedBox(height: 64),
          Text(
            title,
            style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 16, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}