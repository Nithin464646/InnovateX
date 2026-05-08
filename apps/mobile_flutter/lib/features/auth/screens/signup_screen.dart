import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:safeguard_mobile/features/auth/screens/aadhaar_screen.dart';
import 'package:safeguard_mobile/features/auth/screens/verification_success_screen.dart';

class SignupScreen extends StatefulWidget {
  final String role; // 'Woman', 'Child', or 'Parent'

  const SignupScreen({super.key, required this.role});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Role-specific fields
  final _ageController = TextEditingController();
  final _parentPhoneController = TextEditingController();
  String? _relationshipType;
  
  bool _isLoading = false;
  late String _generatedId;

  @override
  void initState() {
    super.initState();
    _generatedId = _generateUniqueId(widget.role.toUpperCase());
  }

  String _generateUniqueId(String prefix) {
    final random = Random();
    final id = random.nextInt(900000) + 100000;
    return '$prefix-$id';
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 32),
            GlassCard(
              child: Column(
                children: [
                  if (widget.role != 'Woman') _buildIdDisplay(),
                  _buildBasicFields(),
                  if (widget.role == 'Child') _buildChildFields(),
                  if (widget.role == 'Parent') _buildParentFields(),
                  const SizedBox(height: 32),
                  GlowingButton(
                    text: 'Create Account',
                    isLoading: _isLoading,
                    onPressed: _handleSignup,
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${widget.role.toUpperCase()} REGISTRATION',
          style: TextStyle(
            color: _getRoleColor(),
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
            fontSize: 12,
          ),
        ).animate().fadeIn().slideX(),
        const SizedBox(height: 8),
        const Text(
          'Join SafeGuard',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: -1,
          ),
        ).animate().fadeIn(delay: 200.ms).slideX(),
      ],
    );
  }

  Widget _buildIdDisplay() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getRoleColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getRoleColor().withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('SYSTEM ID:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white38)),
          Text(
            _generatedId,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _getRoleColor(),
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicFields() {
    return Column(
      children: [
        _buildTextField(label: 'Full Name', controller: _nameController, icon: Icons.person_outline),
        const SizedBox(height: 16),
        if (widget.role != 'Child') ...[
          _buildTextField(label: 'Email Address', controller: _emailController, icon: Icons.alternate_email_rounded, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
        ],
        _buildTextField(label: 'Phone Number', controller: _phoneController, icon: Icons.phone_outlined, keyboardType: TextInputType.phone),
        const SizedBox(height: 16),
        _buildTextField(label: 'Password', controller: _passwordController, icon: Icons.lock_outline_rounded, isPassword: true),
        const SizedBox(height: 16),
        _buildTextField(label: 'Confirm Password', controller: _confirmPasswordController, icon: Icons.lock_reset_rounded, isPassword: true),
      ],
    );
  }

  Widget _buildChildFields() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildTextField(label: 'Age', controller: _ageController, icon: Icons.calendar_today_outlined, keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField(label: 'Parent/Guardian Phone', controller: _parentPhoneController, icon: Icons.contact_phone_outlined, keyboardType: TextInputType.phone),
      ],
    );
  }

  Widget _buildParentFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Relationship Type',
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildDropdown(['Father', 'Mother', 'Guardian']),
      ],
    );
  }


  void _handleSignup() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(2000.ms);
    if (mounted) {
      setState(() => _isLoading = false);
      // All roles are now pre-approved for instant onboarding
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => const VerificationSuccessScreen())
      );
    }
  }

  Color _getRoleColor() {
    switch (widget.role) {
      case 'Woman': return const Color(0xFFEC4899);
      case 'Child': return const Color(0xFF10B981);
      case 'Parent': return const Color(0xFF6366F1);
      default: return const Color(0xFF6366F1);
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              icon: Icon(icon, color: _getRoleColor().withOpacity(0.7), size: 20),
              border: InputBorder.none,
              hintText: 'Enter ${label.toLowerCase()}',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.1), fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(List<String> items) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _relationshipType,
          hint: Text('Select Type', style: TextStyle(color: Colors.white.withOpacity(0.1), fontSize: 14)),
          isExpanded: true,
          dropdownColor: const Color(0xFF1E293B),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          onChanged: (val) => setState(() => _relationshipType = val),
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ),
    );
  }
}
