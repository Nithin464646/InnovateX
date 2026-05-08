import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';

class ChildDetailScreen extends StatefulWidget {
  final String childName;
  final Color themeColor;
  final String batteryLevel;

  const ChildDetailScreen({
    super.key,
    required this.childName,
    required this.themeColor,
    required this.batteryLevel,
  });

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  bool _showCharts = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(300.ms, () {
      if (mounted) setState(() => _showCharts = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "${widget.childName.toUpperCase()}'S PROFILE",
          style: const TextStyle(fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 32),
            const Text("DIGITAL PRESENCE", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white38, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildCustomChart(),
            const SizedBox(height: 32),
            const Text("SAFETY DETAILING", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white38, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildDetailingCards(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return GlassCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: widget.themeColor.withOpacity(0.1),
            child: Icon(Icons.person, color: widget.themeColor, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.childName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1000.ms),
                    const SizedBox(width: 6),
                    const Text("Active Now", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.battery_charging_full_rounded, color: widget.themeColor),
              const SizedBox(height: 4),
              Text(widget.batteryLevel, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildCustomChart() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Screen Time Analysis", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text("Last 7 Days", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildChartBar("Mon", 40, const Color(0xFF6366F1)),
              _buildChartBar("Tue", 60, const Color(0xFF8B5CF6)),
              _buildChartBar("Wed", 30, const Color(0xFFEC4899)),
              _buildChartBar("Thu", 80, Colors.redAccent), // High usage anomaly
              _buildChartBar("Fri", 50, const Color(0xFF6366F1)),
              _buildChartBar("Sat", 90, const Color(0xFF8B5CF6)),
              _buildChartBar("Sun", 70, const Color(0xFFEC4899)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendDot(const Color(0xFF6366F1), "Education"),
              const SizedBox(width: 12),
              _buildLegendDot(const Color(0xFF8B5CF6), "Gaming"),
              const SizedBox(width: 12),
              _buildLegendDot(const Color(0xFFEC4899), "Social"),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildChartBar(String label, double heightPercentage, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutQuart,
          width: 16,
          height: _showCharts ? (heightPercentage * 1.5) : 0, // Max height around 150px
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10)),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10)),
      ],
    );
  }

  Widget _buildDetailingCards() {
    return Column(
      children: [
        _buildDetailCard(
          icon: Icons.security_rounded,
          title: "Cyber Threat Level",
          value: "LOW",
          valueColor: Colors.green,
          subtitle: "No suspicious links detected in SMS/Web.",
        ),
        const SizedBox(height: 12),
        _buildDetailCard(
          icon: Icons.apps_rounded,
          title: "App Usage Alert",
          value: "WARNING",
          valueColor: Colors.orange,
          subtitle: "Snapchat usage exceeded 2 hours today.",
        ),
        const SizedBox(height: 12),
        _buildDetailCard(
          icon: Icons.public_off_rounded,
          title: "Web Filtering",
          value: "STRICT",
          valueColor: const Color(0xFF3B82F6),
          subtitle: "Adult content & gambling blocked.",
        ),
      ],
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildDetailCard({required IconData icon, required String title, required String value, required Color valueColor, required String subtitle}) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: valueColor.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: valueColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: valueColor.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
            child: Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.bold, fontSize: 10)),
          ),
        ],
      ),
    );
  }
}
