import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/providers/user_provider.dart';
import 'role_selection_screen.dart';
import '../search_browse/tutor_discovery_screen.dart';
import '../tutor_dashboard/tutor_home_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Listen to Firebase Auth state changes (Logged in vs Logged out)
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // If they are not logged in, show the role selection screen
        if (!snapshot.hasData) {
          return const RoleSelectionScreen();
        }
        

        // 2. If they ARE logged in, we need to fetch their role from Firestore
        final userId = snapshot.data!.uid;

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .get(),
          builder: (context, firestoreSnapshot) {
            // Show a simple loading spinner while we grab their data
            if (firestoreSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (firestoreSnapshot.hasData && firestoreSnapshot.data!.exists) {
              final userData =
                  firestoreSnapshot.data!.data() as Map<String, dynamic>;
              final role = userData['role'];
              final name = userData['name'];
              final isBanned = userData['isBanned'] ?? false;

              if (isBanned) {
                FirebaseAuth.instance.signOut();
                return const Scaffold(
                  body: Center(
                    child: Text(
                      'Your account has been suspended by an Administrator.',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              // Update Provider (wrapped in Future.microtask to avoid build collisions)
              Future.microtask(() {
                Provider.of<UserProvider>(
                  context,
                  listen: false,
                ).setUser(role, name);
              });

              if (role == 'admin') {
                return const AdminDashboardScreen(); // Send admins here!
              }
              // Route correctly
              if (role == 'student') {
                return const TutorDiscoveryScreen();
              } else {
                return const TutorHomeScreen();
              }
            }

            // Fallback if data is missing
            return const RoleSelectionScreen();
          },
        );
      },
    );
  }
}
