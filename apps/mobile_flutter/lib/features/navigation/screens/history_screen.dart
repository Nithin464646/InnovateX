import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("JOURNEY HISTORY", style: TextStyle(fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildAnalyticsCard(),
          const SizedBox(height: 32),
          const Text("RECENT JOURNEYS", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white38, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildTripCard("Office to Home", "Today, 6:30 PM", "Safe", Colors.green),
          _buildTripCard("Mall to Metro", "Yesterday, 8:15 PM", "Alert Triggered", Colors.red),
          _buildTripCard("Gym to Home", "Oct 12, 7:00 AM", "Safe", Colors.green),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard() {
    return GlassCard(
      child: Column(
        children: [
          const Text("Overall Safety Score", style: TextStyle(color: Colors.white38, fontSize: 12)),
          const SizedBox(height: 8),
          const Text("9.4", style: TextStyle(color: Color(0xFF3B82F6), fontSize: 48, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat("Trips", "24"),
              _buildStat("Alerts", "1"),
              _buildStat("Safe Zones", "12"),
            ],
          )
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  Widget _buildTripCard(String title, String time, String status, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.route_outlined, color: Colors.white54),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(time, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1, end: 0);
  }
}
