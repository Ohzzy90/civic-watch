
import 'package:flutter/material.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D21),
        title: const Text("Privacy Policy", style: TextStyle(color: Colors.white, fontSize: 16)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Civic Watch Privacy Policy",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Last Updated: April 2026",
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            const SizedBox(height: 30),
            _buildSection("1. Information We Collect", "To provide real-time incident reporting, we collect the following data:\n\n• Account Data: Name and email address when you register.\n• Location Data: GPS coordinates (latitude/longitude) ONLY when you explicitly submit a report or view the map.\n• Media: Photos you choose to upload from your camera or gallery to accompany a report."),
            _buildSection("2. How We Use Your Data", "Your data is used strictly to operate the Civic Watch platform. When you post a report, your display name, the location of the incident, and your uploaded media become visible to other users on the public feed and map. We do not track your background location when the app is closed."),
            _buildSection("3. Third-Party Services", "We utilize secure third-party services to power the app:\n\n• Google Firebase: Used for secure authentication, database storage, and push notifications.\n• OpenStreetMap: Used to render the map interface.\n\nThese providers have their own privacy policies governing data security."),
            _buildSection("4. Data Security & Retention", "Your data is stored securely on cloud servers. You may request the deletion of your account and associated reports at any time by contacting our support team or using the in-app settings."),
            _buildSection("5. Changes to This Policy", "We may update this Privacy Policy periodically. Continued use of the Civic Watch app after updates implies acceptance of the revised policy."),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(content, style: TextStyle(color: Colors.grey[400], fontSize: 14, height: 1.6)),
        ],
      ),
    );
  }
}