import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  String _selectedType = "Fire";
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  bool _isSubmitting = false;

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> _incidentTypes = [
    {"label": "Fire", "icon": Icons.local_fire_department},
    {"label": "Accident", "icon": Icons.car_crash},
    {"label": "Medical", "icon": Icons.medical_services},
    {"label": "Hazard", "icon": Icons.warning_amber_rounded},
    {"label": "Security", "icon": Icons.security},
    {"label": "Other", "icon": Icons.more_horiz},
  ];

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
    }
  }

  Future<String> _uploadToCloudinary(File imageFile) async {
    const cloudName = "drclqgbe8"; 
    const uploadPreset = "civic_watch_preset";

    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    
    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final response = await request.send();

    if (response.statusCode == 200) {
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      final jsonMap = jsonDecode(responseString);
      return jsonMap['secure_url'];
    } else {
      debugPrint("Cloudinary Upload Failed: ${response.statusCode}");
      return "";
    }
  }

  Future<void> _submitReport() async {
    final description = _descController.text.trim();
    final locationInput = _locationController.text.trim();

    if (description.isEmpty || locationInput.isEmpty) {
      _showSnackBar("Please fill in both the description and location.");
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String imageUrl = "";
      double lat = 0.0;
      double lng = 0.0;

      if (_selectedImage != null) {
        imageUrl = await _uploadToCloudinary(_selectedImage!);
      }

      try {
        List<Location> locations = await locationFromAddress(locationInput);
        if (locations.isNotEmpty) {
          lat = locations.first.latitude;
          lng = locations.first.longitude;
        }
      } catch (e) {
        debugPrint("Geocoding failed: $e");
      }

      final User? user = FirebaseAuth.instance.currentUser;
      
      await FirebaseFirestore.instance.collection('incidents').add({
        'title': "$_selectedType Incident",
        'category': _selectedType,
        'description': description,
        'location': locationInput,
        'latitude': lat,
        'longitude': lng,
        'timestamp': FieldValue.serverTimestamp(),
        'userId': user?.uid,
        'reporterName': user?.displayName ?? "Anonymous",
        'status': 'Pending',
        'imageUrl': imageUrl, 
      });

      if (mounted) {
        _showSnackBar("Report uploaded successfully!");
        _descController.clear();
        _locationController.clear();
        setState(() {
          _selectedImage = null;
          _selectedType = "Fire";
        });
      }
    } catch (e) {
      _showSnackBar("❌ Submission failed: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating, backgroundColor: const Color(0xFF1A1D21))
    );
  }

  @override
  void dispose() {
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("NEW REPORT", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("SELECT INCIDENT TYPE", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 16),
                
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _incidentTypes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    final type = _incidentTypes[index];
                    final isSelected = _selectedType == type['label'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedType = type['label']),
                      child: _buildTypeCard(type['icon'], type['label'], isSelected),
                    );
                  },
                ),

                const SizedBox(height: 32),
                _buildStyledField(_descController, "What happened?", 4),
                const SizedBox(height: 24),
                _buildStyledField(_locationController, "Street, Area, or Landmark...", 1),

                const SizedBox(height: 32),
                const Text("MEDIA ATTACHMENT", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 12),
                
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 160,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1D21),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                      image: _selectedImage != null 
                        ? DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover) 
                        : null,
                    ),
                    child: _selectedImage == null 
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: Colors.white24, size: 32),
                            SizedBox(height: 8),
                            Text("Tap to add evidence", style: TextStyle(color: Colors.white24, fontSize: 11)),
                          ],
                        ) 
                      : null,
                  ),
                ),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    onPressed: _isSubmitting ? null : _submitReport,
                    child: Text(_isSubmitting ? "TRANSMITTING..." : "SUBMIT REPORT", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
          if (_isSubmitting)
            Container(color: Colors.black87, child: const Center(child: CircularProgressIndicator(color: Color(0xFFE53935)))),
        ],
      ),
    );
  }

  Widget _buildTypeCard(IconData icon, String label, bool isSelected) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFE53935).withOpacity(0.1) : const Color(0xFF1A1D21),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isSelected ? const Color(0xFFE53935) : Colors.white10, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? const Color(0xFFE53935) : Colors.white24),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildStyledField(TextEditingController controller, String hint, int lines) {
    return TextField(
      controller: controller,
      maxLines: lines,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white10),
        filled: true,
        fillColor: const Color(0xFF1A1D21),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.white10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE53935))),
      ),
    );
  }
}