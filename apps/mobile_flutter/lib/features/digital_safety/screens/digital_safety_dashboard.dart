import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DigitalSafetyDashboard extends StatelessWidget {
  const DigitalSafetyDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Safety'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWeeklyNarrative(context),
            const SizedBox(height: 24),
            const Text(
              'Risk Indicators',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildRiskIndicatorGrid(),
            const SizedBox(height: 24),
            _buildConversationStarter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyNarrative(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome, color: Color(0xFF6366F1), size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'AI INSIGHTS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Color(0xFF6366F1),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Your child had 3 conversations this week with an unknown contact showing secrecy patterns.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            'No actual message content was read. The alert is based on behavioral metadata and groomer-like interaction shapes.',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildRiskIndicatorGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildRiskTile('Grooming Pattern', 'Moderate', const Color(0xFFF59E0B)),
        _buildRiskTile('Behavior Shift', 'Low', const Color(0xFF10B981)),
        _buildRiskTile('NSFW Content', 'None', const Color(0xFF10B981)),
        _buildRiskTile('Privacy Score', '8.5/10', const Color(0xFF6366F1)),
      ],
    );
  }

  Widget _buildRiskTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white38)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationStarter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF6366F1).withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Conversation Starter',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          const Text(
            '"Hey, I noticed you\'ve been chatting with some new friends online lately. Is there anyone you\'re excited about talking to? Remember I\'m always here if anyone makes you feel uncomfortable."',
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('COPY SCRIPT'),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF6366F1)),
          ),
        ],
      ),
    );
  }
}
