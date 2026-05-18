import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity, Alert, TextInput } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { COLORS, GRADIENTS, SPACING, TYPOGRAPHY } from '../theme';
import GlassCard from '../components/GlassCard';
import PrimaryButton from '../components/PrimaryButton';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { UserPlus, Trash2, Phone, User, Shield, ChevronLeft } from 'lucide-react-native';

const MAX_CONTACTS = 5;
const STORAGE_KEY = '@emergency_contacts';

interface EmergencyContact {
  id: string;
  name: string;
  phone: string;
}

const EmergencyContactsScreen = ({ navigation }: any) => {
  const [contacts, setContacts] = useState<EmergencyContact[]>([]);
  const [showForm, setShowForm] = useState(false);
  const [newName, setNewName] = useState('');
  const [newPhone, setNewPhone] = useState('');

  // Load saved contacts
  useEffect(() => {
    loadContacts();
  }, []);

  const loadContacts = async () => {
    try {
      const stored = await AsyncStorage.getItem(STORAGE_KEY);
      if (stored) {
        setContacts(JSON.parse(stored));
      }
    } catch (e) {
      console.log('Failed to load contacts');
    }
  };

  const saveContacts = async (updated: EmergencyContact[]) => {
    try {
      await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
      setContacts(updated);
    } catch (e) {
      console.log('Failed to save contacts');
    }
  };

  const handleAdd = () => {
    if (!newName.trim()) {
      Alert.alert('Error', 'Please enter a name');
      return;
    }
    if (!newPhone.trim() || newPhone.length < 10) {
      Alert.alert('Error', 'Please enter a valid phone number');
      return;
    }
    if (contacts.length >= MAX_CONTACTS) {
      Alert.alert('Limit Reached', `You can add a maximum of ${MAX_CONTACTS} emergency contacts.`);
      return;
    }

    const newContact: EmergencyContact = {
      id: Date.now().toString(),
      name: newName.trim(),
      phone: newPhone.trim(),
    };

    const updated = [...contacts, newContact];
    saveContacts(updated);
    setNewName('');
    setNewPhone('');
    setShowForm(false);
    Alert.alert('✓ Contact Added', `${newContact.name} will be notified during emergencies.`);
  };

  const handleDelete = (id: string) => {
    const contact = contacts.find(c => c.id === id);
    Alert.alert(
      'Remove Contact',
      `Remove ${contact?.name} from emergency contacts?`,
      [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Remove',
          style: 'destructive',
          onPress: () => {
            const updated = contacts.filter(c => c.id !== id);
            saveContacts(updated);
          },
        },
      ]
    );
  };

  return (
    <LinearGradient colors={GRADIENTS.dark} style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContent}>
        {/* Header */}
        <View style={styles.header}>
          <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backBtn}>
            <ChevronLeft size={24} color={COLORS.text} />
          </TouchableOpacity>
          <View style={styles.headerContent}>
            <Shield size={32} color={COLORS.primary} />
            <Text style={styles.title}>Emergency Contacts</Text>
            <Text style={styles.subtitle}>
              These people will be notified instantly when SOS is triggered.
            </Text>
          </View>
        </View>

        {/* Contact Count */}
        <GlassCard style={styles.countCard}>
          <Text style={styles.countText}>
            {contacts.length} / {MAX_CONTACTS} contacts added
          </Text>
          <View style={styles.countBar}>
            <View style={[styles.countFill, { width: `${(contacts.length / MAX_CONTACTS) * 100}%` }]} />
          </View>
        </GlassCard>

        {/* Contact List */}
        {contacts.map((contact, index) => (
          <GlassCard key={contact.id} style={styles.contactCard}>
            <View style={styles.contactInfo}>
              <View style={styles.contactAvatar}>
                <Text style={styles.avatarText}>{contact.name.charAt(0).toUpperCase()}</Text>
              </View>
              <View style={styles.contactDetails}>
                <Text style={styles.contactName}>{contact.name}</Text>
                <View style={styles.phoneRow}>
                  <Phone size={12} color={COLORS.textMuted} />
                  <Text style={styles.contactPhone}>{contact.phone}</Text>
                </View>
              </View>
              <View style={styles.priorityBadge}>
                <Text style={styles.priorityText}>#{index + 1}</Text>
              </View>
            </View>
            <TouchableOpacity onPress={() => handleDelete(contact.id)} style={styles.deleteBtn}>
              <Trash2 size={18} color={COLORS.error} />
            </TouchableOpacity>
          </GlassCard>
        ))}

        {/* Empty State */}
        {contacts.length === 0 && !showForm && (
          <GlassCard style={styles.emptyCard}>
            <UserPlus size={48} color={COLORS.textMuted} />
            <Text style={styles.emptyTitle}>No Emergency Contacts</Text>
            <Text style={styles.emptyText}>
              Add up to 5 trusted people who will receive your live location and alerts during an emergency.
            </Text>
          </GlassCard>
        )}

        {/* Add Form */}
        {showForm && (
          <GlassCard style={styles.formCard}>
            <Text style={styles.formTitle}>Add New Contact</Text>
            <View style={styles.inputContainer}>
              <User size={18} color={COLORS.textMuted} style={styles.inputIcon} />
              <TextInput
                style={styles.input}
                placeholder="Full Name"
                placeholderTextColor={COLORS.textMuted}
                value={newName}
                onChangeText={setNewName}
              />
            </View>
            <View style={styles.inputContainer}>
              <Phone size={18} color={COLORS.textMuted} style={styles.inputIcon} />
              <TextInput
                style={styles.input}
                placeholder="Phone Number"
                placeholderTextColor={COLORS.textMuted}
                keyboardType="phone-pad"
                value={newPhone}
                onChangeText={setNewPhone}
              />
            </View>
            <View style={styles.formButtons}>
              <TouchableOpacity onPress={() => setShowForm(false)} style={styles.cancelBtn}>
                <Text style={styles.cancelBtnText}>Cancel</Text>
              </TouchableOpacity>
              <TouchableOpacity onPress={handleAdd} style={styles.saveBtn}>
                <Text style={styles.saveBtnText}>Save Contact</Text>
              </TouchableOpacity>
            </View>
          </GlassCard>
        )}

        {/* Add Button */}
        {!showForm && contacts.length < MAX_CONTACTS && (
          <PrimaryButton
            title="+ Add Emergency Contact"
            onPress={() => setShowForm(true)}
            style={styles.addButton}
          />
        )}

        {/* Info */}
        <GlassCard style={styles.infoCard}>
          <Text style={styles.infoTitle}>How it works</Text>
          <Text style={styles.infoText}>• When SOS triggers, all contacts get SMS with your live location</Text>
          <Text style={styles.infoText}>• Contact #1 receives an auto-call first</Text>
          <Text style={styles.infoText}>• Location updates sent every 3 seconds during emergency</Text>
          <Text style={styles.infoText}>• Audio evidence shared when you mark yourself safe</Text>
        </GlassCard>
      </ScrollView>
    </LinearGradient>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1 },
  scrollContent: { padding: SPACING.lg, paddingTop: 50, paddingBottom: 40 },
  header: { marginBottom: 24 },
  backBtn: { marginBottom: 16 },
  headerContent: { alignItems: 'center' },
  title: { ...TYPOGRAPHY.h1, marginTop: 10 },
  subtitle: { ...TYPOGRAPHY.body, color: COLORS.textMuted, textAlign: 'center', marginTop: 6 },
  countCard: { padding: SPACING.md, marginBottom: 20, alignItems: 'center' },
  countText: { ...TYPOGRAPHY.caption, color: COLORS.text, marginBottom: 8, fontWeight: 'bold' },
  countBar: { width: '100%', height: 4, backgroundColor: 'rgba(255,255,255,0.1)', borderRadius: 2 },
  countFill: { height: 4, backgroundColor: COLORS.primary, borderRadius: 2 },
  contactCard: { padding: SPACING.md, marginBottom: 12, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  contactInfo: { flexDirection: 'row', alignItems: 'center', flex: 1 },
  contactAvatar: { width: 40, height: 40, borderRadius: 20, backgroundColor: COLORS.primary, justifyContent: 'center', alignItems: 'center', marginRight: 12 },
  avatarText: { color: 'white', fontSize: 18, fontWeight: 'bold' },
  contactDetails: { flex: 1 },
  contactName: { ...TYPOGRAPHY.body, fontWeight: 'bold', color: COLORS.text },
  phoneRow: { flexDirection: 'row', alignItems: 'center', marginTop: 2 },
  contactPhone: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, marginLeft: 4 },
  priorityBadge: { backgroundColor: 'rgba(99, 102, 241, 0.2)', paddingHorizontal: 8, paddingVertical: 2, borderRadius: 10, marginRight: 10 },
  priorityText: { color: COLORS.primary, fontSize: 11, fontWeight: 'bold' },
  deleteBtn: { padding: 8 },
  emptyCard: { padding: SPACING.xl, alignItems: 'center', marginBottom: 20 },
  emptyTitle: { ...TYPOGRAPHY.h3, marginTop: 16, color: COLORS.text },
  emptyText: { ...TYPOGRAPHY.body, color: COLORS.textMuted, textAlign: 'center', marginTop: 8 },
  formCard: { padding: SPACING.lg, marginBottom: 20 },
  formTitle: { ...TYPOGRAPHY.h3, marginBottom: 16, color: COLORS.text },
  inputContainer: { flexDirection: 'row', alignItems: 'center', backgroundColor: 'rgba(255,255,255,0.05)', borderRadius: 12, borderWidth: 1, borderColor: COLORS.border, marginBottom: 12, paddingHorizontal: 12 },
  inputIcon: { marginRight: 8 },
  input: { flex: 1, height: 48, color: COLORS.text, fontSize: 16 },
  formButtons: { flexDirection: 'row', justifyContent: 'space-between', marginTop: 8 },
  cancelBtn: { flex: 1, height: 44, justifyContent: 'center', alignItems: 'center', marginRight: 8, borderRadius: 12, borderWidth: 1, borderColor: COLORS.border },
  cancelBtnText: { color: COLORS.textMuted, fontWeight: '600' },
  saveBtn: { flex: 1, height: 44, justifyContent: 'center', alignItems: 'center', marginLeft: 8, borderRadius: 12, backgroundColor: COLORS.primary },
  saveBtnText: { color: 'white', fontWeight: 'bold' },
  addButton: { marginBottom: 20 },
  infoCard: { padding: SPACING.md },
  infoTitle: { ...TYPOGRAPHY.caption, color: COLORS.primary, fontWeight: 'bold', marginBottom: 8 },
  infoText: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, marginBottom: 4 },
});

export default EmergencyContactsScreen;
