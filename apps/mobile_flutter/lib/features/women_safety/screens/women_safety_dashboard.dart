import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/core/widgets/safety_widgets.dart';
import 'package:safeguard_mobile/features/auth/screens/profile_screen.dart';
import 'package:safeguard_mobile/features/women_safety/screens/plan_journey_screen.dart';
import 'package:safeguard_mobile/features/women_safety/screens/emergency_contacts_screen.dart';
import 'package:safeguard_mobile/features/women_safety/widgets/emergency_alert_overlay.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class WomanDashboard extends StatefulWidget {
  const WomanDashboard({super.key});

  @override
  State<WomanDashboard> createState() => _WomanDashboardState();
}

class _WomanDashboardState extends State<WomanDashboard> {
  bool _isSOSActive = false;
  bool _isJourneyActive = false;
  bool _showThreatAlert = false;
  double _safetyScore = 0.0;
  String _sosKeyword = "Help Me";
  bool _isListening = true;
  bool _isPregnant = false;
  String _linkCode = "SG-8829";
  LatLng _currentLocation = const LatLng(28.6139, 77.2090); // Default fallback
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionStream;
  late stt.SpeechToText _speech;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initPermissions();
    _initLocation();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (_isListening && !_isSOSActive) _startListening();
        }
      },
      onError: (errorNotification) => print('Error: $errorNotification'),
    );
    if (available && _isListening) {
      _startListening();
    }
  }

  void _startListening() async {
    if (!_isListening || _isSOSActive) return;
    
    await _speech.listen(
      onResult: (result) {
        String words = result.recognizedWords.toLowerCase();
        String keyword = _sosKeyword.toLowerCase();
        if (words.contains(keyword)) {
          setState(() {
            _isSOSActive = true;
          });
          _showSOSAlert(context);
        }
      },
      listenMode: stt.ListenMode.confirmation,
    );
  }

  Future<void> _initPermissions() async {
    await Permission.microphone.request();
  }

  Future<void> _initLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          // Only move if the controller is attached and camera is ready
          try {
            _mapController.move(_currentLocation, _mapController.camera.zoom);
          } catch (e) {
            // Map not fully initialized yet
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Real-time Map Background
          _buildMap(),
          
          // Cinematic Overlays
          _buildTopBar(),
          _buildDashboardContent(),
          
          // SOS Activation Panel
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: SOSActionButton(
                isActive: _isSOSActive,
                onPressed: () {
                  setState(() => _isSOSActive = !_isSOSActive);
                  if (_isSOSActive) _showSOSAlert(context);
                },
              ),
            ),
          ),

          // Voice Activation Feedback Overlay
          if (_isListening && !_isSOSActive)
            Positioned(
              bottom: 150,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.mic_none_rounded, color: Color(0xFF3B82F6), size: 14),
                      const SizedBox(width: 8),
                      Text("Listening for '$_sosKeyword'", style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3000.ms),

          // Threat Alert Overlay
          if (_showThreatAlert)
            EmergencyAlertOverlay(
              isPregnant: _isPregnant,
              onDismiss: () => setState(() => _showThreatAlert = false),
              onConfirm: () {
                setState(() {
                  _showThreatAlert = false;
                  _isSOSActive = true;
                });
                _showSOSAlert(context);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return Container(
      color: const Color(0xFF0F172A),
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _currentLocation,
          initialZoom: 15,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.innovatex.safeguard',
          ),
        // AI Safety Heatmap Overlays
        CircleLayer(
          circles: [
            // User Precision Indicator
            CircleMarker(
              point: _currentLocation,
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderStrokeWidth: 1,
              borderColor: const Color(0xFF3B82F6).withOpacity(0.3),
              useRadiusInMeter: true,
              radius: 100,
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _currentLocation,
              width: 80,
              height: 80,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                  ).animate(onPlay: (c) => c.repeat()).scale(duration: 2000.ms).fadeOut(),
                  const Icon(Icons.my_location_rounded, color: Color(0xFF3B82F6), size: 28),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black87, Colors.transparent],
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("COMMAND CENTER", style: TextStyle(fontSize: 10, letterSpacing: 3, color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text("Verified Protection", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
                  child: const CircleAvatar(
                    backgroundColor: Colors.white10,
                    child: Icon(Icons.person_outline, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Plan Journey Search Bar
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PlanJourneyScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: Color(0xFF3B82F6), size: 20),
                    const SizedBox(width: 12),
                    Text("Where are you heading?", style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14)),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.2, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent() {
    return Positioned(
      top: 190, // Adjusted for search bar
      left: 20,
      right: 20,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: SafetyScoreWidget(score: _safetyScore)),
              const SizedBox(width: 16),
              Expanded(
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatusRow("GPS", "ACTIVE", Colors.green),
                      const SizedBox(height: 12),
                      _buildStatusRow("AI MONITOR", _isJourneyActive ? "ON" : "OFF", _isJourneyActive ? const Color(0xFF8B5CF6) : Colors.white24),
                      const SizedBox(height: 12),
                      _buildStatusRow("SYNC", "LIVE", const Color(0xFF3B82F6)),
                    ],
                  ),
                ),
              ),
            ],
          ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => setState(() {
              _isJourneyActive = !_isJourneyActive;
              _safetyScore = _isJourneyActive ? 9.8 : 0.0;
            }),
            child: JourneyProgressCard(
              source: _isJourneyActive ? "Current Location" : "No Active Journey",
              destination: _isJourneyActive ? "Scanning Route..." : "Tap search to plan",
              progress: _isJourneyActive ? 0.1 : 0.0,
              eta: _isJourneyActive ? "CALCULATING" : "TAP TO START",
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 16),
          // Emergency Contacts Shortcut
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EmergencyContactsScreen())),
            child: GlassCard(
              child: Row(
                children: [
                  const Icon(Icons.people_outline_rounded, color: Color(0xFF3B82F6), size: 20),
                  const SizedBox(width: 12),
                  const Expanded(child: Text("Manage Safety Circle", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
                    child: const Text("5 SLOTS", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 16),
          _buildSafetyProfile(),
          const SizedBox(height: 16),
          _buildVoiceSettings(),
          const SizedBox(height: 16),
          _buildEmergencyServices(),
          const SizedBox(height: 100), // Extra space for SOS button
        ],
      ),
    );
  }

  Widget _buildSafetyProfile() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("SAFETY PROFILE", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.pregnant_woman_rounded, color: Colors.pinkAccent, size: 20),
                  SizedBox(width: 12),
                  Text("Pregnant Mode", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Switch(
                value: _isPregnant,
                onChanged: (val) => setState(() => _isPregnant = val),
                activeColor: Colors.pinkAccent,
              ),
            ],
          ),
          if (_isPregnant)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text("Priority ambulance dispatch and medical records sharing enabled.", 
                style: TextStyle(color: Colors.pinkAccent, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          const Divider(color: Colors.white10, height: 32),
          GestureDetector(
            onTap: _showLinkCodeDialog,
            child: Row(
              children: [
                const Icon(Icons.qr_code_2_rounded, color: Color(0xFF3B82F6), size: 20),
                const SizedBox(width: 12),
                const Expanded(child: Text("Link Safety Circle", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
                Text(_linkCode, style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyServices() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _callService("Police"),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.local_police_rounded, color: Colors.blue),
                  SizedBox(height: 8),
                  Text("CALL POLICE", style: TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: () => _callService("Ambulance"),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.withOpacity(0.2)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.medical_services_rounded, color: Colors.red),
                  SizedBox(height: 8),
                  Text("AMBULANCE", style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLinkCodeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Share Link Code", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Ask your emergency contact to enter this code in their app to link with your account.", style: TextStyle(color: Colors.white60, fontSize: 13)),
            const SizedBox(height: 24),
            Text(_linkCode, style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 40, fontWeight: FontWeight.bold, letterSpacing: 4)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CLOSE")),
        ],
      ),
    );
  }

  void _callService(String service) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Calling $service...")),
    );
  }

  Widget _buildVoiceSettings() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("VOICE ACTIVATION", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("Hands-Free Emergency", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Switch(
                value: _isListening,
                onChanged: (val) {
                  setState(() => _isListening = val);
                  if (val) {
                    _startListening();
                  } else {
                    _speech.stop();
                  }
                },
                activeColor: const Color(0xFF3B82F6),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text("Say your custom keyword to trigger SOS instantly, start recording, and alert contacts.", 
            style: TextStyle(color: Colors.white38, fontSize: 12, height: 1.4)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _showKeywordDialog,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.record_voice_over_rounded, color: Color(0xFF3B82F6), size: 18),
                  const SizedBox(width: 12),
                  const Expanded(child: Text("Custom Keyword", style: TextStyle(fontSize: 13, color: Colors.white70))),
                  Text(_sosKeyword, style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(width: 8),
                  const Icon(Icons.edit_rounded, color: Colors.white24, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0);
  }

  void _showKeywordDialog() {
    final controller = TextEditingController(text: _sosKeyword);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Set Custom Keyword", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter keyword (e.g. Help Me)",
            hintStyle: TextStyle(color: Colors.white24),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          TextButton(
            onPressed: () {
              setState(() => _sosKeyword = controller.text);
              Navigator.pop(context);
            },
            child: const Text("SAVE", style: TextStyle(color: Color(0xFF3B82F6))),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white38, fontWeight: FontWeight.bold)),
        Text(value, style: TextStyle(fontSize: 10, color: valueColor, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showSOSAlert(BuildContext context) {
    if (_isSOSActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              const SizedBox(width: 12),
              const Text("SOS ACTIVATED: ALERTING AUTHORITIES", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
}
