import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/features/auth/screens/profile_screen.dart';
import 'package:safeguard_mobile/features/onboarding/screens/role_selection_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _audioDetectionEnabled = true;
  bool _backgroundTrackingEnabled = true;
  bool _notificationsEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _audioDetectionEnabled = prefs.getBool('setting_audio_detection') ?? true;
      _backgroundTrackingEnabled = prefs.getBool('setting_background_tracking') ?? true;
      _notificationsEnabled = prefs.getBool('setting_notifications') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _updateSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _handleLogout() async {
    // Show confirmation dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Log Out", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to securely log out of your SafeGuard session?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("CANCEL", style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("LOG OUT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_role'); // Clear saved session
      // Clear any other session data here
      
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("SETTINGS", style: TextStyle(fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSettingsSection("ACCOUNT"),
          _buildActionTile(
            icon: Icons.person_outline, 
            title: "Personal Information",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
          ),
          _buildActionTile(
            icon: Icons.shield_outlined, 
            title: "Privacy & Data",
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Privacy settings are up to date"))),
          ),
          
          const SizedBox(height: 32),
          _buildSettingsSection("SAFETY INTELLIGENCE"),
          _buildToggleTile(
            icon: Icons.volume_up_outlined, 
            title: "Audio Threat Detection", 
            subtitle: "AI listens for distress patterns",
            value: _audioDetectionEnabled,
            onChanged: (val) {
              setState(() => _audioDetectionEnabled = val);
              _updateSetting('setting_audio_detection', val);
            },
          ),
          _buildToggleTile(
            icon: Icons.location_on_outlined, 
            title: "Background Tracking", 
            subtitle: "Keep map active when app is closed",
            value: _backgroundTrackingEnabled,
            onChanged: (val) {
              setState(() => _backgroundTrackingEnabled = val);
              _updateSetting('setting_background_tracking', val);
            },
          ),
          
          const SizedBox(height: 32),
          _buildSettingsSection("APP PREFERENCES"),
          _buildToggleTile(
            icon: Icons.notifications_none_rounded, 
            title: "Emergency Notifications", 
            value: _notificationsEnabled,
            onChanged: (val) {
              setState(() => _notificationsEnabled = val);
              _updateSetting('setting_notifications', val);
            },
          ),
          _buildActionTile(
            icon: Icons.help_outline_rounded, 
            title: "Help & Support Center",
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Support team contacted"))),
          ),
          
          const SizedBox(height: 40),
          Center(
            child: TextButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout_rounded, color: Colors.red),
              label: const Text("LOG OUT SECURELY", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, letterSpacing: 1)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                backgroundColor: Colors.red.withOpacity(0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 40),
          Center(
            child: Text("SafeGuard Core v1.2.0\nEnd-to-End Encrypted", textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(title, style: const TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white38, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildActionTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF3B82F6), size: 20),
              const SizedBox(width: 16),
              Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16))),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon, 
    required String title, 
    String? subtitle,
    required bool value, 
    required Function(bool) onChanged
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Row(
          children: [
            Icon(icon, color: value ? const Color(0xFF3B82F6) : Colors.white38, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: value ? Colors.white : Colors.white70, fontSize: 16)),
                  if (subtitle != null)
                    Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 10)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF3B82F6),
              inactiveTrackColor: Colors.white10,
            ),
          ],
        ),
      ),
    );
  }
}
