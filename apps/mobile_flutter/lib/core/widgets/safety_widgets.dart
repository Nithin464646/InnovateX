import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';

class SafetyScoreWidget extends StatelessWidget {
  final double score; // 0.0 to 10.0
  final String label;

  const SafetyScoreWidget({super.key, required this.score, this.label = "Safety Score"});

  @override
  Widget build(BuildContext context) {
    Color scoreColor = score > 8 ? const Color(0xFF10B981) : (score > 5 ? Colors.orange : Colors.red);
    
    return GlassCard(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 80,
                width: 80,
                child: CircularProgressIndicator(
                  value: score / 10,
                  strokeWidth: 8,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                ),
              ).animate().rotate(duration: 1000.ms),
              Text(
                score.toStringAsFixed(1),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            label.toUpperCase(),
            style: const TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white38, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class SOSActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isActive;

  const SOSActionButton({super.key, required this.onPressed, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse rings
          if (isActive) ...[
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red.withOpacity(0.3), width: 2),
              ),
            ).animate(onPlay: (c) => c.repeat()).scale(duration: 1500.ms, begin: const Offset(1, 1), end: const Offset(1.5, 1.5)).fadeOut(),
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red.withOpacity(0.2), width: 1),
              ),
            ).animate(onPlay: (c) => c.repeat()).scale(delay: 500.ms, duration: 1500.ms, begin: const Offset(1, 1), end: const Offset(1.5, 1.5)).fadeOut(),
          ],
          
          Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: isActive ? [Colors.red, Colors.redAccent] : [const Color(0xFF1E293B), const Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: isActive ? Colors.red.withOpacity(0.5) : Colors.black26,
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
              border: Border.all(color: isActive ? Colors.white24 : Colors.red.withOpacity(0.5), width: 2),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isActive ? Icons.emergency_share_rounded : Icons.sos_rounded, color: Colors.white, size: 40),
                  const SizedBox(height: 4),
                  Text(
                    isActive ? "ACTIVE" : "SOS",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class JourneyProgressCard extends StatelessWidget {
  final String source;
  final String destination;
  final double progress;
  final String eta;

  const JourneyProgressCard({
    super.key,
    required this.source,
    required this.destination,
    required this.progress,
    required this.eta,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("ACTIVE JOURNEY", style: TextStyle(fontSize: 10, letterSpacing: 2, color: Color(0xFF6366F1), fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(eta, style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: Colors.white30, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(source, style: const TextStyle(fontSize: 13, color: Colors.white70), overflow: TextOverflow.ellipsis)),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward_rounded, color: Colors.white24, size: 14)),
              const Icon(Icons.flag_rounded, color: Color(0xFF6366F1), size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(destination, style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
