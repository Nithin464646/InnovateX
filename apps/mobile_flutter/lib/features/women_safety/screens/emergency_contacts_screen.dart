import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:safeguard_mobile/core/widgets/futuristic_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyContact {
  final String name;
  final String phone;
  final String role; // 'Family', 'Friend', 'Police'

  EmergencyContact({required this.name, required this.phone, required this.role});

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone, 'role': role};
  factory EmergencyContact.fromJson(Map<String, dynamic> json) => 
    EmergencyContact(name: json['name'], phone: json['phone'], role: json['role']);
}

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  List<EmergencyContact> _contacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? contactsJson = prefs.getString('emergency_contacts');
    if (contactsJson != null) {
      final List<dynamic> decoded = jsonDecode(contactsJson);
      setState(() {
        _contacts = decoded.map((item) => EmergencyContact.fromJson(item)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_contacts.map((item) => item.toJson()).toList());
    await prefs.setString('emergency_contacts', encoded);
  }

  void _addContact(String name, String phone, String role) {
    if (_contacts.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 5 emergency contacts allowed')),
      );
      return;
    }
    setState(() {
      _contacts.add(EmergencyContact(name: name, phone: phone, role: role));
      _saveContacts();
    });
  }

  void _removeContact(int index) {
    setState(() {
      _contacts.removeAt(index);
      _saveContacts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("SAFETY CIRCLE", style: TextStyle(fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildHeader(),
                const SizedBox(height: 32),
                Expanded(
                  child: _contacts.isEmpty 
                    ? _buildEmptyState()
                    : ListView.builder(
                        itemCount: _contacts.length,
                        itemBuilder: (context, index) => _buildContactCard(_contacts[index], index),
                      ),
                ),
                const SizedBox(height: 20),
                if (_contacts.length < 5)
                  GlowingButton(
                    text: "ADD NEW CONTACT",
                    onPressed: () => _showAddContactDialog(context),
                  ).animate().fadeIn(delay: 600.ms),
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
        const Text("Your Safety Circle", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -1)),
        const SizedBox(height: 8),
        Text(
          "These people will be notified instantly during an SOS event.",
          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, size: 64, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text("No contacts added yet", style: TextStyle(color: Colors.white24)),
        ],
      ),
    );
  }

  Widget _buildContactCard(EmergencyContact contact, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: _getRoleColor(contact.role).withOpacity(0.1),
              child: Icon(_getRoleIcon(contact.role), color: _getRoleColor(contact.role), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("${contact.role} • ${contact.phone}", style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.white24),
              onPressed: () => _removeContact(index),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0);
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'Family': return const Color(0xFF3B82F6);
      case 'Friend': return const Color(0xFF8B5CF6);
      case 'Police': return const Color(0xFFEF4444);
      default: return Colors.white;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'Family': return Icons.family_restroom_rounded;
      case 'Friend': return Icons.person_outline_rounded;
      case 'Police': return Icons.local_police_rounded;
      default: return Icons.person;
    }
  }

  void _showAddContactDialog(BuildContext context) {
    String name = "";
    String phone = "";
    String role = "Family";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 32),
        decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("ADD TO CIRCLE", style: TextStyle(fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.bold, color: Color(0xFF3B82F6))),
            const SizedBox(height: 24),
            _buildDialogField("Full Name", (val) => name = val),
            const SizedBox(height: 16),
            _buildDialogField("Phone Number", (val) => phone = val, keyboardType: TextInputType.phone),
            const SizedBox(height: 24),
            const Text("Contact Role", style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildRoleSelector((val) => role = val),
            const SizedBox(height: 32),
            GlowingButton(
              text: "ADD CONTACT",
              onPressed: () {
                if (name.isNotEmpty && phone.isNotEmpty) {
                  _addContact(name, phone, role);
                  Navigator.pop(context);
                }
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField(String label, Function(String) onChanged, {TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(16)),
          child: TextField(
            onChanged: onChanged,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(border: InputBorder.none, hintText: "Enter $label", hintStyle: TextStyle(color: Colors.white.withOpacity(0.1))),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleSelector(Function(String) onSelected) {
    return StatefulBuilder(
      builder: (context, setModalState) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ['Family', 'Friend', 'Police'].map((r) {
            bool isSelected = r == "Family"; // Initial placeholder
            return GestureDetector(
              onTap: () => onSelected(r),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Text(r, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
