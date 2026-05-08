import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/features/auth/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selectedRole;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFF0F172A),
          image: DecorationImage(
            image: AssetImage('assets/images/bg_grid.png'), // Placeholder or fallback
            opacity: 0.05,
            repeat: ImageRepeat.repeat,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                const Text(
                  'IDENTITY',
                  style: TextStyle(
                    color: Color(0xFF6366F1),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    fontSize: 12,
                  ),
                ).animate().fadeIn().slideX(),
                const SizedBox(height: 8),
                const Text(
                  'Select your role',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1,
                  ),
                ).animate().fadeIn(delay: 200.ms).slideX(),
                const SizedBox(height: 8),
                Text(
                  'Configure SafeGuard for your specific needs.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 16,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideX(),
                const SizedBox(height: 40),
                
                Expanded(
                  child: ListView(
                    children: [
                      _buildRoleCard(
                        'Woman',
                        'Active physical safety & Aadhaar verified protection.',
                        Icons.female_rounded,
                        const Color(0xFFEC4899),
                      ),
                      _buildRoleCard(
                        'Child',
                        'Quiet monitoring & immediate emergency assistance.',
                        Icons.child_care_rounded,
                        const Color(0xFF10B981),
                      ),
                      _buildRoleCard(
                        'Parent',
                        'Monitor digital safety & real-time child tracking.',
                        Icons.family_restroom_rounded,
                        const Color(0xFF6366F1),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                GlowingButton(
                  text: 'Continue',
                  onPressed: _selectedRole == null 
                    ? () {} 
                    : () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('user_role', _selectedRole!);
                        
                        if (mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => LoginScreen(role: _selectedRole!)),
                          );
                        }
                      },
                  color: _selectedRole == null ? Colors.grey : null,
                ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5, end: 0),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(String title, String subtitle, IconData icon, Color accentColor) {
    bool isSelected = _selectedRole == title;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = title),
      child: AnimatedContainer(
        duration: 300.ms,
        margin: const EdgeInsets.only(bottom: 16),
        child: GlassCard(
          borderColor: isSelected ? accentColor : Colors.white.withOpacity(0.1),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accentColor.withOpacity(0.3)),
                ),
                child: Icon(icon, color: accentColor, size: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.5),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle_rounded, color: accentColor)
                    .animate()
                    .scale()
                    .fadeIn(),
            ],
          ),
        ),
      ).animate(target: isSelected ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.02, 1.02)),
    );
  }
}
