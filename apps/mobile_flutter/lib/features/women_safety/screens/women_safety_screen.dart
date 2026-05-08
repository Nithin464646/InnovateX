import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

class WomenSafetyScreen extends StatefulWidget {
  const WomenSafetyScreen({super.key});

  @override
  State<WomenSafetyScreen> createState() => _WomenSafetyScreenState();
}

class _WomenSafetyScreenState extends State<WomenSafetyScreen> {
  bool _isJourneyActive = false;
  double _safetyScore = 4.8;
  
  /*
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(28.6139, 77.2090), // New Delhi
    zoom: 14,
  );
  */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Map Placeholder
          Container(
            color: const Color(0xFF0F172A),
            child: const Center(
              child: Icon(Icons.map_outlined, size: 80, color: Colors.white10),
            ),
          ),
          // const GoogleMap(
          //   initialCameraPosition: _initialPosition,
          //   myLocationButtonEnabled: false,
          //   zoomControlsEnabled: false,
          //   mapType: MapType.normal,
          // ),
          
          // Gradient Overlay for readability
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    Colors.black.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),
          
          // Top Bar: Safety Score
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSafetyBadge(),
                CircleAvatar(
                  backgroundColor: Colors.white10,
                  child: IconButton(
                    icon: const Icon(Icons.person_outline, color: Colors.white),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Panel: Journey Controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 12, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Text(
            'ROUTE SCORE: $_safetyScore/5.0',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).slideX(begin: -0.2, end: 0);
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isJourneyActive ? 'Current Journey' : 'Where are you going?',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _isJourneyActive 
                          ? 'Real-time monitoring active'
                          : 'Plan a safe route to your destination',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              _buildSOSButton(),
            ],
          ),
          const SizedBox(height: 24),
          
          if (!_isJourneyActive) ...[
            _buildSearchField(),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _isJourneyActive = true),
              child: const Text('START SECURE JOURNEY'),
            ),
          ] else ...[
            _buildJourneyStats(),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _isJourneyActive = false),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white10,
              ),
              child: const Text('END JOURNEY'),
            ),
          ],
          
          const SizedBox(height: 20),
        ],
      ),
    ).animate().slideY(begin: 0.5, end: 0, duration: 600.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildSOSButton() {
    return GestureDetector(
      onLongPress: () {
        // Trigger SOS
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.5), width: 2),
        ),
        child: const Icon(
          Icons.sos_rounded,
          color: Color(0xFFEF4444),
          size: 32,
        ),
      ).animate(onPlay: (controller) => controller.repeat())
       .shimmer(duration: 2000.ms, color: Colors.redAccent.withOpacity(0.5)),
    );
  }

  Widget _buildSearchField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: 'Enter destination...',
          border: InputBorder.none,
          icon: Icon(Icons.location_on_outlined, color: Colors.white38),
        ),
      ),
    );
  }

  Widget _buildJourneyStats() {
    return Row(
      children: [
        _buildStatCard('ETA', '12 min', Icons.timer_outlined),
        const SizedBox(width: 12),
        _buildStatCard('Risk', 'Low', Icons.security_outlined),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF6366F1)),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
