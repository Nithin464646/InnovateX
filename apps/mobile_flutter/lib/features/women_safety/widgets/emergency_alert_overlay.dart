import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';

class EmergencyAlertOverlay extends StatefulWidget {
  final VoidCallback onDismiss;
  final VoidCallback onConfirm;

  const EmergencyAlertOverlay({
    super.key,
    required this.onDismiss,
    required this.onConfirm,
  });

  @override
  State<EmergencyAlertOverlay> createState() => _EmergencyAlertOverlayState();
}

class _EmergencyAlertOverlayState extends State<EmergencyAlertOverlay> {
  int _secondsLeft = 10;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _timer?.cancel();
        widget.onConfirm();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulsing Danger Icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withOpacity(0.1),
                  border: Border.all(color: Colors.red.withOpacity(0.5), width: 2),
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 64),
              ).animate(onPlay: (c) => c.repeat()).scale(duration: 1000.ms, begin: const Offset(1, 1), end: const Offset(1.2, 1.2)).fadeOut(),
              
              const SizedBox(height: 40),
              const Text(
                "THREAT DETECTED",
                style: TextStyle(color: Colors.red, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2),
              ).animate().shimmer(duration: 2000.ms, color: Colors.white),
              
              const SizedBox(height: 16),
              const Text(
                "SafeGuard AI detected distress audio. Alerting authorities in:",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              
              const SizedBox(height: 40),
              
              // Countdown
              Text(
                "0:$_secondsLeft",
                style: const TextStyle(color: Colors.white, fontSize: 80, fontWeight: FontWeight.bold),
              ),
              
              const SizedBox(height: 60),
              
              GlowingButton(
                text: "I AM SAFE (DISMISS)",
                onPressed: widget.onDismiss,
                color: Colors.white10,
              ),
              
              const SizedBox(height: 20),
              const Text(
                "Emergency contacts will be notified automatically",
                style: TextStyle(color: Colors.white24, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
