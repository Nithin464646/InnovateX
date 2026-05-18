import React, { useState } from 'react';
import { View, Text, StyleSheet, ScrollView, TextInput, TouchableOpacity, Alert } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { COLORS, GRADIENTS, SPACING, TYPOGRAPHY } from '../theme';
import GlassCard from '../components/GlassCard';
import PrimaryButton from '../components/PrimaryButton';
import { MapPin, Navigation, Clock, Car, ChevronLeft, Shield, AlertTriangle, Crosshair } from 'lucide-react-native';
import * as Location from 'expo-location';

const TRANSPORT_MODES = [
  { id: 'walk', label: '🚶 Walk', speed: 5 },
  { id: 'auto', label: '🛺 Auto', speed: 25 },
  { id: 'cab', label: '🚗 Cab', speed: 35 },
  { id: 'bus', label: '🚌 Bus', speed: 20 },
  { id: 'bike', label: '🏍️ Bike', speed: 40 },
];

const JourneyPlanScreen = ({ navigation }: any) => {
  const [startLocation, setStartLocation] = useState('');
  const [destination, setDestination] = useState('');
  const [transportMode, setTransportMode] = useState('cab');
  const [etaMinutes, setEtaMinutes] = useState('30');
  const [riskScore, setRiskScore] = useState<number | null>(null);
  const [isAnalyzing, setIsAnalyzing] = useState(false);
  const [usingCurrentLocation, setUsingCurrentLocation] = useState(false);

  // Auto-detect current location for start
  const useCurrentLocation = async () => {
    try {
      const { status } = await Location.requestForegroundPermissionsAsync();
      if (status !== 'granted') {
        Alert.alert('Permission Denied', 'Enable location to use this feature.');
        return;
      }
      setUsingCurrentLocation(true);
      const loc = await Location.getCurrentPositionAsync({});
      
      // Reverse geocode to get address
      const addresses = await Location.reverseGeocodeAsync({
        latitude: loc.coords.latitude,
        longitude: loc.coords.longitude,
      });
      
      if (addresses.length > 0) {
        const addr = addresses[0];
        const locationName = [addr.name, addr.street, addr.district, addr.city].filter(Boolean).join(', ');
        setStartLocation(locationName || `${loc.coords.latitude.toFixed(4)}, ${loc.coords.longitude.toFixed(4)}`);
      } else {
        setStartLocation(`${loc.coords.latitude.toFixed(4)}, ${loc.coords.longitude.toFixed(4)}`);
      }
      setUsingCurrentLocation(false);
    } catch (error) {
      setUsingCurrentLocation(false);
      Alert.alert('Error', 'Could not get current location.');
    }
  };

  const analyzeRoute = () => {
    if (!startLocation.trim() || !destination.trim()) {
      Alert.alert('Missing Info', 'Please enter both start and destination locations.');
      return;
    }

    setIsAnalyzing(true);

    // Simulate AI route analysis
    setTimeout(() => {
      const hour = new Date().getHours();
      let score = 25; // base safe score

      // Time-based risk
      if (hour >= 22 || hour < 5) score += 35;
      else if (hour >= 19) score += 15;

      // Transport mode risk
      if (transportMode === 'walk') score += 20;
      else if (transportMode === 'auto') score += 10;

      // Random variation for demo
      score += Math.floor(Math.random() * 15);
      score = Math.min(100, score);

      setRiskScore(score);
      setIsAnalyzing(false);
    }, 1500);
  };

  const startJourney = () => {
    navigation.navigate('JourneyActive', {
      startLocation,
      destination,
      transportMode,
      etaMinutes: parseInt(etaMinutes) || 30,
      riskScore: riskScore || 30,
    });
  };

  const getRiskLabel = (score: number) => {
    if (score >= 70) return { label: 'HIGH RISK', color: '#EF4444' };
    if (score >= 40) return { label: 'MODERATE', color: '#F59E0B' };
    return { label: 'LOW RISK', color: '#10B981' };
  };

  return (
    <LinearGradient colors={GRADIENTS.dark} style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContent}>
        <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backBtn}>
          <ChevronLeft size={24} color={COLORS.text} />
        </TouchableOpacity>

        <View style={styles.header}>
          <Navigation size={36} color={COLORS.primary} />
          <Text style={styles.title}>Plan Your Journey</Text>
          <Text style={styles.subtitle}>AI will monitor your entire route for safety</Text>
        </View>

        {/* Start Location */}
        <GlassCard style={styles.inputCard}>
          <View style={styles.inputRow}>
            <View style={[styles.dot, { backgroundColor: '#10B981' }]} />
            <TextInput
              style={styles.input}
              placeholder="Starting location"
              placeholderTextColor={COLORS.textMuted}
              value={startLocation}
              onChangeText={setStartLocation}
            />
            <TouchableOpacity onPress={useCurrentLocation} style={styles.locationBtn}>
              <Crosshair size={18} color={COLORS.primary} />
            </TouchableOpacity>
          </View>
          {!startLocation && (
            <TouchableOpacity onPress={useCurrentLocation} style={styles.useLocationLink}>
              <Text style={styles.useLocationText}>
                {usingCurrentLocation ? '📍 Detecting...' : '📍 Use my current location'}
              </Text>
            </TouchableOpacity>
          )}
        </GlassCard>

        {/* Destination */}
        <GlassCard style={styles.inputCard}>
          <View style={styles.inputRow}>
            <View style={[styles.dot, { backgroundColor: '#EF4444' }]} />
            <TextInput
              style={styles.input}
              placeholder="Destination"
              placeholderTextColor={COLORS.textMuted}
              value={destination}
              onChangeText={setDestination}
            />
          </View>
        </GlassCard>

        {/* Transport Mode */}
        <Text style={styles.sectionLabel}>TRANSPORT MODE</Text>
        <View style={styles.modeGrid}>
          {TRANSPORT_MODES.map((mode) => (
            <TouchableOpacity
              key={mode.id}
              style={[styles.modeBtn, transportMode === mode.id && styles.modeBtnActive]}
              onPress={() => setTransportMode(mode.id)}
            >
              <Text style={[styles.modeBtnText, transportMode === mode.id && styles.modeBtnTextActive]}>
                {mode.label}
              </Text>
            </TouchableOpacity>
          ))}
        </View>

        {/* ETA */}
        <Text style={styles.sectionLabel}>EXPECTED TRAVEL TIME</Text>
        <GlassCard style={styles.etaCard}>
          <Clock size={20} color={COLORS.primary} />
          <TextInput
            style={styles.etaInput}
            keyboardType="numeric"
            value={etaMinutes}
            onChangeText={setEtaMinutes}
          />
          <Text style={styles.etaUnit}>minutes</Text>
        </GlassCard>

        {/* Analyze Button */}
        <PrimaryButton
          title={isAnalyzing ? "Analyzing Route..." : "🛡️ Analyze Route Safety"}
          onPress={analyzeRoute}
          isLoading={isAnalyzing}
          style={styles.analyzeBtn}
        />

        {/* Risk Score Result */}
        {riskScore !== null && (
          <GlassCard style={styles.riskCard}>
            <View style={styles.riskHeader}>
              <Shield size={24} color={getRiskLabel(riskScore).color} />
              <Text style={[styles.riskLabel, { color: getRiskLabel(riskScore).color }]}>
                {getRiskLabel(riskScore).label}
              </Text>
            </View>
            <View style={styles.riskBarContainer}>
              <View style={[styles.riskBar, { width: `${riskScore}%`, backgroundColor: getRiskLabel(riskScore).color }]} />
            </View>
            <Text style={styles.riskScore}>Safety Score: {100 - riskScore}/100</Text>

            <View style={styles.riskDetails}>
              <Text style={styles.riskDetail}>• Route monitored by AI threat engine</Text>
              <Text style={styles.riskDetail}>• Live GPS tracking every 3 seconds</Text>
              <Text style={styles.riskDetail}>• Auto-alert if ETA exceeded by 5 min</Text>
              <Text style={styles.riskDetail}>• Deviation detection active</Text>
            </View>

            <PrimaryButton
              title="🚀 Start Protected Journey"
              onPress={startJourney}
              style={styles.startBtn}
            />
          </GlassCard>
        )}
      </ScrollView>
    </LinearGradient>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1 },
  scrollContent: { padding: SPACING.lg, paddingTop: 50, paddingBottom: 40 },
  backBtn: { marginBottom: 10 },
  header: { alignItems: 'center', marginBottom: 30 },
  title: { ...TYPOGRAPHY.h1, marginTop: 10 },
  subtitle: { ...TYPOGRAPHY.body, color: COLORS.textMuted, marginTop: 4 },
  inputCard: { padding: 14, marginBottom: 12 },
  inputRow: { flexDirection: 'row', alignItems: 'center' },
  dot: { width: 12, height: 12, borderRadius: 6, marginRight: 12 },
  input: { flex: 1, color: COLORS.text, fontSize: 16, height: 40 },
  locationBtn: { padding: 8, borderRadius: 20, backgroundColor: 'rgba(99,102,241,0.15)' },
  useLocationLink: { marginTop: 8, paddingLeft: 24 },
  useLocationText: { color: COLORS.primary, fontSize: 13, fontWeight: '600' },
  sectionLabel: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, fontWeight: 'bold', marginTop: 20, marginBottom: 10, letterSpacing: 1 },
  modeGrid: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  modeBtn: { paddingVertical: 10, paddingHorizontal: 16, borderRadius: 20, borderWidth: 1, borderColor: COLORS.border, backgroundColor: 'rgba(255,255,255,0.03)' },
  modeBtnActive: { borderColor: COLORS.primary, backgroundColor: 'rgba(99,102,241,0.15)' },
  modeBtnText: { color: COLORS.textMuted, fontSize: 13, fontWeight: '600' },
  modeBtnTextActive: { color: COLORS.primary },
  etaCard: { flexDirection: 'row', alignItems: 'center', padding: 14 },
  etaInput: { color: COLORS.text, fontSize: 24, fontWeight: 'bold', marginHorizontal: 12, width: 60, textAlign: 'center' },
  etaUnit: { color: COLORS.textMuted, fontSize: 14 },
  analyzeBtn: { marginTop: 24 },
  riskCard: { padding: SPACING.lg, marginTop: 20 },
  riskHeader: { flexDirection: 'row', alignItems: 'center', marginBottom: 12 },
  riskLabel: { fontSize: 18, fontWeight: '900', marginLeft: 10, letterSpacing: 1 },
  riskBarContainer: { height: 6, backgroundColor: 'rgba(255,255,255,0.1)', borderRadius: 3, marginBottom: 8 },
  riskBar: { height: 6, borderRadius: 3 },
  riskScore: { ...TYPOGRAPHY.caption, color: COLORS.text, fontWeight: 'bold', marginBottom: 12 },
  riskDetails: { marginBottom: 16 },
  riskDetail: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, marginBottom: 4 },
  startBtn: { marginTop: 8 },
});

export default JourneyPlanScreen;
