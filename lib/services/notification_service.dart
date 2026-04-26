import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  static final DateTime _appStartTime = DateTime.now(); 

  static Future<void> initialize() async {

    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initSettings = 
        InitializationSettings(android: androidSettings);
        
    await _notificationsPlugin.initialize(initSettings);


    await _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();


    _listenForNewIncidents();
  }

  static void _listenForNewIncidents() {
    FirebaseFirestore.instance
        .collection('incidents')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
            for (var change in snapshot.docChanges) {
              if (change.type == DocumentChangeType.added) {
                final data = change.doc.data();
                if (data != null && data['timestamp'] != null) {
                  DateTime incidentTime = (data['timestamp'] as Timestamp).toDate();
                  
                  if (incidentTime.isAfter(_appStartTime)) {
                    _showNotification(
                      data['title'] ?? 'New Alert', 
                      data['location'] ?? 'Check map for details'
                    );
                  }
                }
              }
            }
        });
  }

  static Future<void> _showNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'emergency_channel',
      'Emergency Alerts',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
    
    await _notificationsPlugin.show(
      DateTime.now().millisecond, // Unique ID
      '🚨 $title',
      body,
      platformDetails,
    );
  }
}