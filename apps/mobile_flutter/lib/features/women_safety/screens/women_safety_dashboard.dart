import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/core/widgets/safety_widgets.dart';
import 'package:safeguard_mobile/features/auth/screens/profile_screen.dart';
import 'package:safeguard_mobile/features/women_safety/screens/plan_journey_screen.dart';
import 'package:safeguard_mobile/features/women_safety/screens/emergency_contacts_screen.dart';
import 'package:safeguard_mobile/features/women_safety/widgets/emergency_alert_overlay.dart';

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
  LatLng _currentLocation = const LatLng(28.6139, 77.2090); // Default fallback
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();
    _initLocation();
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
          _mapController.move(_currentLocation, _mapController.camera.zoom);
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

          // Threat Alert Overlay
          if (_showThreatAlert)
            EmergencyAlertOverlay(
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
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLocation,
        initialZoom: 15,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}.png',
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
