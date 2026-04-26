import 'package:citizen_reporter/views/pages/incident_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  List<Marker> _incidentMarkers = [];
  
  LatLng _currentCenter = const LatLng(5.0377, 7.9128); 
  bool _isLoadingLocation = true;
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _initLocationLogic();
    _listenToIncidents();
  }

  Future<void> _initLocationLogic() async {
    Position? lastPosition = await Geolocator.getLastKnownPosition();
    if (lastPosition != null && mounted) {
      setState(() {
        _currentCenter = LatLng(lastPosition.latitude, lastPosition.longitude);
      });
      _mapController.move(_currentCenter, 14.0);
    }

    await _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) setState(() => _isLoadingLocation = false);
      return;
    }

    permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) setState(() => _isLoadingLocation = false);
        return; 
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) setState(() => _isLoadingLocation = false);
      return;
    }

    _permissionGranted = true;
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high
    );

    if (mounted) {
      setState(() {
        _currentCenter = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });
      _mapController.move(_currentCenter, 14.0);
    }
  }

  Color _getMarkerColor(String category) {
    switch (category) {
      case 'Fire': return Colors.redAccent;
      case 'Medical': return Colors.blueAccent;
      case 'Accident': return Colors.orangeAccent;
      case 'Security': return Colors.purpleAccent;
      default: return Colors.red;
    }
  }

  void _listenToIncidents() {
    FirebaseFirestore.instance.collection('incidents').snapshots().listen((snapshot) {
      final List<Marker> markers = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final double lat = (data['latitude'] ?? 0.0).toDouble();
        final double lng = (data['longitude'] ?? 0.0).toDouble();
        final String title = data['title'] ?? "Incident";
        final String category = data['category'] ?? "General";

        if (lat != 0.0 && lng != 0.0) {
          markers.add(
            Marker(
              point: LatLng(lat, lng),
              width: 150,
              height: 90,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => IncidentDetailPage(incidentData: data),
                    ),
                  );
                },
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1D21),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _getMarkerColor(category), width: 1.5),
                        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
                      ),
                      child: Text(
                        title,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Icon(Icons.location_on, color: _getMarkerColor(category), size: 35),
                  ],
                ),
              ),
            ),
          );
        }
      }
      if (mounted) setState(() => _incidentMarkers = markers);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.citizen_reporter.app',
                tileBuilder: (context, tileWidget, tile) {
                  return ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      -1, 0, 0, 0, 255,
                      0, -1, 0, 0, 255,
                      0, 0, -1, 0, 255,
                      0, 0, 0, 1, 0,
                    ]),
                    child: tileWidget,
                  );
                },
              ),
              MarkerLayer(markers: _incidentMarkers),

              if (_permissionGranted && !_isLoadingLocation)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentCenter,
                      width: 25,
                      height: 25,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: 0.6), 
                              blurRadius: 12, 
                              spreadRadius: 4
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          if (_isLoadingLocation)
            const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D21),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10)],
                ),
                child: const TextField(
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    icon: Icon(Icons.search, color: Colors.grey),
                    hintText: "Search areas...",
                    hintStyle: TextStyle(color: Colors.white24),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            right: 20,
            bottom: 30,
            child: FloatingActionButton(
              backgroundColor: const Color(0xFF1A1D21),
              elevation: 4,
              child: const Icon(Icons.my_location, color: Colors.white),
              onPressed: () => _determinePosition(),
            ),
          ),
        ],
      ),
    );
  }
}