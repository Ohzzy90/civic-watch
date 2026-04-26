
import 'package:flutter/material.dart';

class TermsOfService extends StatelessWidget {
  const TermsOfService({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D21),
        title: const Text("Terms of Service", style: TextStyle(color: Colors.white, fontSize: 16)),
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
              "Civic Watch Terms of Service",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Last Updated: April 2026",
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            const SizedBox(height: 30),
            _buildSection("1. Acceptance of Terms", "By creating an account and using Civic Watch, you agree to abide by these Terms of Service. If you do not agree, you may not use the application."),
            _buildSection("2. Purpose of the Application", "Civic Watch is designed to facilitate community awareness and incident reporting. It is NOT a replacement for official emergency services (e.g., 112, 911). Always contact local authorities directly in life-threatening situations."),
            _buildSection("3. User Conduct & Acceptable Use", "You agree to submit accurate, truthful, and relevant reports. You are strictly prohibited from:\n\n• Submitting false, misleading, or prank reports.\n• Uploading graphic, abusive, or inappropriate media.\n• Using the platform to harass, dox, or target specific individuals.\n\nViolations will result in immediate account termination and potential reporting to local authorities."),
            _buildSection("4. User-Generated Content", "By uploading photos, descriptions, and locations to Civic Watch, you grant us a non-exclusive, royalty-free license to display and distribute this content within the app to other users for the purpose of public awareness."),
            _buildSection("5. Limitation of Liability", "Civic Watch acts as an information aggregator. We do not guarantee the accuracy, completeness, or timeliness of any user-submitted report. We are not liable for any damages, injuries, or losses resulting from reliance on the information provided on this platform."),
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