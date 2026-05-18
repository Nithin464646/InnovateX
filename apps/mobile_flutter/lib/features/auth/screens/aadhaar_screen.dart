import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/features/auth/services/aadhaar_service.dart';
import 'package:safeguard_mobile/features/auth/screens/otp_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AadhaarVerificationScreen extends StatefulWidget {
  const AadhaarVerificationScreen({super.key});

  @override
  State<AadhaarVerificationScreen> createState() => _AadhaarVerificationScreenState();
}

class _AadhaarVerificationScreenState extends State<AadhaarVerificationScreen> {
  final _aadhaarController = TextEditingController();
  bool _isLoading = false;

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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'IDENTITY VERIFICATION',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                fontSize: 12,
              ),
            ).animate().fadeIn().slideX(),
            const SizedBox(height: 8),
            const Text(
              'Aadhaar Check',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: -1,
              ),
            ).animate().fadeIn(delay: 200.ms).slideX(),
            const SizedBox(height: 12),
            Text(
              'To ensure a safe environment for everyone, we verify the identity of all female users.',
              style: TextStyle(color: Colors.white.withOpacity(0.5)),
            ).animate().fadeIn(delay: 400.ms).slideX(),
            const SizedBox(height: 40),
            
            GlassCard(
              child: Column(
                children: [
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.badge_outlined, color: const Color(0xFF10B981).withOpacity(0.5), size: 48),
                        const SizedBox(height: 12),
                        const Text(
                          'Enter 12-digit Aadhaar Number',
                          style: TextStyle(color: Colors.white38, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildAadhaarInput(),
                  const SizedBox(height: 32),
                  GlowingButton(
                    text: 'Verify Identity',
                    color: const Color(0xFF10B981),
                    isLoading: _isLoading,
                    onPressed: () async {
                      if (_aadhaarController.text.length < 12) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a valid 12-digit Aadhaar number')),
                        );
                        return;
                      }

                      setState(() => _isLoading = true);
                      
                      try {
                        final service = AadhaarApiService();
                        // For hackathon demo, we use a placeholder token if none exists
                        final prefs = await SharedPreferences.getInstance();
                        final token = prefs.getString('auth_token') ?? 'demo_token';
                        
                        final result = await service.sendOtp(_aadhaarController.text, token);
                        
                        if (mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OtpVerificationScreen(
                                referenceId: result['reference_id'] ?? 'demo_ref',
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: ${e.toString()}')),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _isLoading = false);
                      }
                    },
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 32),
            _buildSecurityNotice(),
          ],
        ),
      ),
    );
  }

  Widget _buildAadhaarInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
      ),
      child: TextField(
        controller: _aadhaarController,
        keyboardType: TextInputType.number,
        maxLength: 12,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          letterSpacing: 4,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
        decoration: const InputDecoration(
          counterText: "",
          border: InputBorder.none,
          hintText: '0000 0000 0000',
          hintStyle: TextStyle(color: Colors.white10),
        ),
      ),
    );
  }

  Widget _buildSecurityNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_person_outlined, color: Colors.white24, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your data is encrypted and processed via government-approved Sandbox APIs. We never store your full Aadhaar number.',
              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
