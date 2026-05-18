import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';

class PlanJourneyScreen extends StatefulWidget {
  const PlanJourneyScreen({super.key});

  @override
  State<PlanJourneyScreen> createState() => _PlanJourneyScreenState();
}

class _PlanJourneyScreenState extends State<PlanJourneyScreen> {
  final _sourceController = TextEditingController(text: "Current Location");
  final _destinationController = TextEditingController();
  bool _showRoutes = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("PLAN JOURNEY", style: TextStyle(fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildSearchSection(),
            if (_showRoutes) ...[
              const SizedBox(height: 40),
              const Text("AI SAFETY INTELLIGENCE", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildAIIntelligenceCard(),
              const SizedBox(height: 32),
              const Text("RECOMMENDED ROUTES", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white38, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildRouteCard("Safest Route", "via Central Park", "9.8", Colors.green, "24 min"),
              _buildRouteCard("Fastest Route", "via Express Way", "7.2", Colors.orange, "18 min"),
              _buildRouteCard("Balanced Route", "via Metro Station", "8.5", Colors.blue, "21 min"),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Plan Secure Path", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -1)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              TextField(
                controller: _sourceController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  icon: const Icon(Icons.my_location_rounded, color: Color(0xFF3B82F6), size: 18),
                  hintText: "Enter source...",
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                  border: InputBorder.none,
                ),
              ),
              Divider(color: Colors.white.withOpacity(0.05), height: 1),
              TextField(
                controller: _destinationController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  icon: const Icon(Icons.flag_rounded, color: Color(0xFFF43F5E), size: 18),
                  hintText: "Enter destination...",
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                  border: InputBorder.none,
                ),
                onSubmitted: (val) {
                  if (val.isNotEmpty) setState(() => _showRoutes = true);
                },
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: 0.1, end: 0),
      ],
    );
  }

  Widget _buildAIIntelligenceCard() {
    return GlassCard(
      borderColor: const Color(0xFF3B82F6).withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFF3B82F6), size: 20),
              const SizedBox(width: 12),
              const Text("AI Risk Analysis", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Text("LOW RISK", style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "SafeGuard AI has scanned 1,420+ data points including street lighting, recent activity, and patrol frequency. The central route is currently the most secure option.",
            style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat(Icons.lightbulb_outline_rounded, "Good Lighting"),
              const SizedBox(width: 16),
              _buildMiniStat(Icons.shield_outlined, "Active Patrols"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF3B82F6)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white38)),
      ],
    );
  }

  Widget _buildRouteCard(String title, String path, String score, Color color, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        borderColor: color.withOpacity(0.2),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(score, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
                  const Text("SAFETY", style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white38)),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(path, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(time, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
                const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white10),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1, end: 0);
  }
}
