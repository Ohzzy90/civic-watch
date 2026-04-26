import 'package:citizen_reporter/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:citizen_reporter/views/pages/report_page.dart';
import 'package:citizen_reporter/views/pages/profile_page.dart';
import 'package:citizen_reporter/views/pages/maps_page.dart';
import 'package:citizen_reporter/views/pages/incident_detail_page.dart';
import 'package:citizen_reporter/services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  final User? user = FirebaseAuth.instance.currentUser;

  final List<Widget> _pages = [
    const FeedView(),
    const MapPage(),
    const ReportPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    NotificationService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      drawer: Drawer(
        backgroundColor: const Color(0xFF0F1113),
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFFE53935)),
              accountName: Text(
                user?.displayName ?? "Officer", 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
              ),
              accountEmail: Text(user?.email ?? "responder@civicwatch.org"),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Color(0xFFE53935), size: 40),
              ),
            ),
            _buildDrawerItem(Icons.notifications_active_outlined, "Alert Radius", trailing: "2km"),
            _buildDrawerItem(Icons.contact_phone_outlined, "Emergency Contacts"),
            _buildDrawerItem(Icons.history, "My Report History"),
            _buildDrawerItem(Icons.settings_outlined, "Settings"),
            const Spacer(),
            const Divider(color: Colors.white10),
            _buildDrawerItem(
              Icons.logout, 
              "Log Out", 
              color: Colors.red,
              onTap: () async {
                await AuthService().signOut();
              }
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                    child: const Icon(Icons.menu, color: Colors.white),
                  ),
                  const Text(
                    "CIVIC WATCH",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _currentIndex = 3),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.grey[900],
                      child: const Icon(Icons.person, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(child: _pages[_currentIndex]),
          ],
        ),
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0F1113),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFE53935),
        unselectedItemColor: Colors.white38,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'FEED'),
          BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: 'MAP'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'REPORT'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'PROFILE'),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, {String? trailing, Color color = Colors.white, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color, fontSize: 14)),
      trailing: trailing != null ? Text(trailing, style: const TextStyle(color: Color(0xFFE53935))) : null,
      onTap: onTap ?? () {},
    );
  }
}

class FeedView extends StatelessWidget {
  const FeedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('incidents').snapshots(),
          builder: (context, snapshot) {
            int activeCount = 0;
            int resolvedTodayCount = 0;


            if (snapshot.hasData) {
              final allDocs = snapshot.data!.docs;
              final now = DateTime.now();
              final startOfToday = DateTime(now.year, now.month, now.day);

              for (var doc in allDocs) {
                final data = doc.data() as Map<String, dynamic>;
                final status = data['status'] ?? 'Pending';
                
                if (status != 'Resolved' && status != 'Closed') {
                  activeCount++;
                }

                if (status == 'Resolved' && data['timestamp'] != null) {
                  DateTime incidentDate = (data['timestamp'] as Timestamp).toDate();
                  if (incidentDate.isAfter(startOfToday)) {
                    resolvedTodayCount++;
                  }
                }
              }
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  _buildStatCard(activeCount.toString(), "ACTIVE ALERTS", const Color(0xFFE53935)),
                  const SizedBox(width: 12),
                  _buildStatCard(resolvedTodayCount.toString(), "RESOLVED TODAY", const Color(0xFF43A047)),
                ],
              ),
            );
          },
        ),
        
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text("Recent Incidents", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('incidents')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text("Error loading incidents", style: TextStyle(color: Colors.white)));
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFFE53935)));
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Center(
                  child: Text("No incidents reported yet.", style: TextStyle(color: Colors.grey)),
                );
              }

              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  
                  String timeAgo = "Just now";
                  if (data['timestamp'] != null) {
                    DateTime dt = (data['timestamp'] as Timestamp).toDate();
                    timeAgo = DateFormat.jm().format(dt); 
                  }

                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => IncidentDetailPage(incidentData: data))
                    ),
                    child: _buildIncidentCard(
                      category: data['category'] ?? "General",
                      time: timeAgo,
                      title: data['title'] ?? "Untitled Incident",
                      location: data['location'] ?? "Unknown Location",
                      desc: data['description'] ?? "No description provided.",
                      imageUrl: data['imageUrl'],
                      isLive: data['status'] == 'Verified',
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String val, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: const Color(0xFF1A1D21), borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(val, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildIncidentCard({
    required String category, 
    required String time, 
    required String title, 
    required String location, 
    required String desc, 
    String? imageUrl,
    bool isLive = false
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(color: const Color(0xFF1A1D21), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 160, width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white10, 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20))
                ),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        child: Image.network(imageUrl, fit: BoxFit.cover),
                      )
                    : const Icon(Icons.image, color: Colors.white12, size: 40),
              ),
              Positioned(
                top: 12, left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(8)),
                  child: Text(category.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ),
              if (isLive)
                Positioned(
                  top: 12, right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                    child: const Text("● LIVE", style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
                    Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(location, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 10),
                Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}