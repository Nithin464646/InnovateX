import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';

class PlanJourneyScreen extends StatefulWidget {
  const PlanJourneyScreen({super.key});

  @override
  State<PlanJourneyScreen> createState() => _PlanJourneyScreenState();
}

class _PlanJourneyScreenState extends State<PlanJourneyScreen> {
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
        const Text("Where are you heading?", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -1)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: TextField(
            controller: _destinationController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              icon: const Icon(Icons.search_rounded, color: Color(0xFF3B82F6)),
              hintText: "Enter destination...",
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
              border: InputBorder.none,
            ),
            onSubmitted: (val) {
              if (val.isNotEmpty) setState(() => _showRoutes = true);
            },
          ),
        ).animate().fadeIn().slideY(begin: 0.1, end: 0),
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
