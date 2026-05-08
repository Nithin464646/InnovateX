import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/features/parent_safety/screens/child_detail_screen.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  final List<LatLng> _childrenLocations = [
    const LatLng(28.6139, 77.2090),
    const LatLng(28.6239, 77.2190),
  ];
  bool _showSOSAlert = false;
  String _alertingChild = "Leo";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Monitoring Map
          _buildMonitoringMap(),
          
          // Cinematic Overlays
          _buildTopOverlay(),
          _buildBottomDraggablePanel(),

          // SOS Alert Overlay (Simulated for Demo)
          if (_showSOSAlert)
            _buildSOSAlertOverlay(),
        ],
      ),
    );
  }

  Widget _buildSOSAlertOverlay() {
    return Container(
      color: Colors.red.withOpacity(0.4),
      child: Center(
        child: GlassCard(
          borderColor: Colors.red,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 64)
                  .animate(onPlay: (c) => c.repeat())
                  .scale(duration: 1000.ms)
                  .shimmer(),
              const SizedBox(height: 24),
              Text(
                "EMERGENCY: $_alertingChild",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 8),
              const Text(
                "SOS Triggered • Audio Recording Active",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: GlowingButton(
                      text: "VIEW LOCATION",
                      onPressed: () => setState(() => _showSOSAlert = false),
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildMonitoringMap() {
    return FlutterMap(
      options: const MapOptions(
        initialCenter: LatLng(28.6139, 77.2090),
        initialZoom: 14,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
          subdomains: const ['a', 'b', 'c', 'd'],
          userAgentPackageName: 'com.innovatex.safeguard',
        ),
        MarkerLayer(
          markers: _childrenLocations.asMap().entries.map((entry) {
            return Marker(
              point: entry.value,
              width: 80,
              height: 80,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      entry.key == 0 ? "Leo" : "Mia",
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Icon(Icons.location_on_rounded, color: Color(0xFF6366F1), size: 30),
                ],
              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2000.ms),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTopOverlay() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black87, Colors.transparent],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("GUARDIAN INTELLIGENCE", style: TextStyle(fontSize: 10, letterSpacing: 3, color: Color(0xFF6366F1), fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text("Monitoring 2 Children", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.notifications_active_outlined, color: Color(0xFF6366F1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomDraggablePanel() {
    return DraggableScrollableSheet(
      initialChildSize: 0.3,
      minChildSize: 0.15,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 20)],
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    const Text("LINKED CHILDREN", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 1.5)),
                    const SizedBox(height: 20),
                    _buildLinkChildButton(),
                    const SizedBox(height: 16),
                    _buildChildItem("Leo", "Near School • Safe", "98%", const Color(0xFF10B981)),
                    _buildChildItem("Mia", "At Home • Safe", "45%", Colors.orange),
                    const SizedBox(height: 32),
                    const Text("REALTIME ALERT FEED", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 1.5)),
                    const SizedBox(height: 16),
                    _buildAlertItem("Mia entered 'Home' Safe Zone", "2 mins ago", Icons.check_circle_rounded, Colors.green),
                    _buildAlertItem("Leo's battery is low (15%)", "10 mins ago", Icons.battery_alert_rounded, Colors.orange),
                    const SizedBox(height: 20),
                    _buildDemoTrigger(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDemoTrigger() {
    return GestureDetector(
      onTap: () => setState(() => _showSOSAlert = true),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withOpacity(0.1)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bug_report_rounded, color: Colors.red, size: 14),
            SizedBox(width: 8),
            Text("DEMO: TRIGGER CHILD SOS", style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildChildItem(String name, String status, String battery, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChildDetailScreen(
              childName: name,
              themeColor: statusColor,
              batteryLevel: battery,
            ),
          ),
        ),
        child: GlassCard(
          child: Row(
            children: [
              CircleAvatar(radius: 20, backgroundColor: statusColor.withOpacity(0.1), child: Icon(Icons.person, color: statusColor)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(status, style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Icon(Icons.battery_4_bar_rounded, size: 14, color: battery == "98%" ? Colors.green : Colors.orange),
                      const SizedBox(width: 4),
                      Text(battery, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Text("LIVE", style: TextStyle(fontSize: 10, color: Color(0xFF6366F1), fontWeight: FontWeight.bold, letterSpacing: 1)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLinkChildButton() {
    return GestureDetector(
      onTap: _showLinkChildDialog,
      child: DottedBorderCard(
        color: const Color(0xFF6366F1),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_link_rounded, color: Color(0xFF6366F1), size: 20),
            SizedBox(width: 12),
            Text("LINK NEW CHILD DEVICE", style: TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  void _showLinkChildDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Enter Linking Code", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter the 6-digit code shown on your child's device.", style: TextStyle(color: Colors.white60, fontSize: 13)),
            const SizedBox(height: 24),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
              textAlign: TextAlign.center,
              keyboardType: TextInputType.text,
              maxLength: 7,
              decoration: const InputDecoration(
                hintText: "CH-XXXX",
                hintStyle: TextStyle(color: Colors.white10),
                counterText: "",
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Linking child device...")));
            },
            child: const Text("LINK", style: TextStyle(color: Color(0xFF6366F1))),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertItem(String title, String time, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.02), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(icon, color: color.withOpacity(0.5), size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 13, color: Colors.white70))),
          Text(time, style: const TextStyle(fontSize: 10, color: Colors.white24)),
        ],
      ),
    );
  }
}
