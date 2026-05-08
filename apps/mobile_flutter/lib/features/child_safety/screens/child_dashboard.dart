import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/core/widgets/safety_widgets.dart';
import 'package:safeguard_mobile/features/women_safety/widgets/emergency_alert_overlay.dart';

class ChildDashboard extends StatefulWidget {
  const ChildDashboard({super.key});

  @override
  State<ChildDashboard> createState() => _ChildDashboardState();
}

class _ChildDashboardState extends State<ChildDashboard> {
  bool _isSOSActive = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [
                  const Color(0xFF10B981).withOpacity(0.05),
                  const Color(0xFF0F172A),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildHeader(),
                    const SizedBox(height: 32),
                    _buildSafetyStatus(),
                    const SizedBox(height: 24),
                    _buildGuardianCard(),
                    const SizedBox(height: 24),
                    _buildLinkCard(),
                    const Spacer(),
                    _buildSOSSection(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          if (_isSOSActive)
            EmergencyAlertOverlay(
              onDismiss: () => setState(() => _isSOSActive = false),
              onConfirm: () {
                setState(() => _isSOSActive = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.red,
                    content: Text("ALERTS SENT TO PARENTS & AUTHORITIES", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("CHILD SAFETY MODE", style: TextStyle(fontSize: 10, letterSpacing: 3, color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text("You are Protected", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
        const CircleAvatar(
          radius: 24,
          backgroundColor: Color(0xFF10B981),
          child: Icon(Icons.child_care_rounded, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildSafetyStatus() {
    return GlassCard(
      borderColor: const Color(0xFF10B981).withOpacity(0.2),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.security_rounded, color: Color(0xFF10B981)),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("LIVE TRACKING", style: TextStyle(fontSize: 10, color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 4),
                const Text("Sharing with Parent", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Icon(Icons.wifi_rounded, color: Color(0xFF10B981), size: 16)
              .animate(onPlay: (c) => c.repeat())
              .fadeIn(duration: 1000.ms)
              .fadeOut(delay: 1000.ms),
        ],
      ),
    ).animate().fadeIn().slideX();
  }

  Widget _buildGuardianCard() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("LINKED GUARDIAN", style: TextStyle(fontSize: 10, color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 16),
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white10,
                child: Icon(Icons.person, color: Colors.white70),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Sarah Mitchell", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text("Guardian • Primary", style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.call_rounded, color: Color(0xFF10B981)),
                style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.05)),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX();
  }

  Widget _buildLinkCard() {
    return GlassCard(
      borderColor: const Color(0xFF10B981).withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("LINK TO PARENT", style: TextStyle(fontSize: 10, color: Color(0xFF10B981), fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 16),
          const Text("Share this code with your parent to link your devices.", style: TextStyle(color: Colors.white38, fontSize: 12)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: const Center(
              child: Text(
                "CH-4492",
                style: TextStyle(color: Color(0xFF10B981), fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideX();
  }

  Widget _buildSOSSection() {
    return Center(
      child: Column(
        children: [
          const Text(
            "PRESS FOR EMERGENCY HELP",
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white38),
          ),
          const SizedBox(height: 24),
          SOSActionButton(
            isActive: _isSOSActive,
            onPressed: () {
              setState(() => _isSOSActive = !_isSOSActive);
            },
          ),
          const SizedBox(height: 24),
          const Text(
            "SafeGuard is watching over you",
            style: TextStyle(fontSize: 12, color: Colors.white24, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0);
  }
}
