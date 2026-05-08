import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/features/navigation/root_navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VerificationSuccessScreen extends StatelessWidget {
  const VerificationSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              const Color(0xFF10B981).withOpacity(0.1),
              const Color(0xFF0F172A),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                _buildSuccessBadge(),
                const SizedBox(height: 40),
                const Text(
                  'IDENTITY VERIFIED',
                  style: TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    fontSize: 14,
                  ),
                ).animate().fadeIn().slideY(begin: 0.2, end: 0),
                const SizedBox(height: 12),
                const Text(
                  'Welcome to SafeGuard',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 16),
                Text(
                  'Your credentials have been verified and secured with enterprise-grade encryption. You are now protected.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 16,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
                const Spacer(),
                GlowingButton(
                  text: 'Enter Dashboard',
                  color: const Color(0xFF10B981),
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    final role = prefs.getString('user_role') ?? 'Woman';
                    
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => RootNavigation(role: role)),
                        (route) => false,
                      );
                    }
                  },
                ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5, end: 0),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessBadge() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 180,
          width: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF10B981).withOpacity(0.05),
          ),
        ).animate(onPlay: (c) => c.repeat()).scale(
          duration: 2000.ms,
          begin: const Offset(1, 1),
          end: const Offset(1.2, 1.2),
          curve: Curves.easeInOut,
        ).fadeOut(),
        
        Container(
          height: 120,
          width: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF10B981).withOpacity(0.1),
            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3), width: 2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withOpacity(0.2),
                blurRadius: 30,
              ),
            ],
          ),
          child: const Icon(
            Icons.verified_user_rounded,
            color: Color(0xFF10B981),
            size: 60,
          ),
        ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack),
      ],
    );
  }
}
