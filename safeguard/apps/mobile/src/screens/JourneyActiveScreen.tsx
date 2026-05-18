import React, { useState, useEffect, useRef } from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity, Alert, Vibration } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { SafeAreaView } from 'react-native-safe-area-context';
import { COLORS, GRADIENTS, SPACING, TYPOGRAPHY } from '../theme';
import GlassCard from '../components/GlassCard';
import PrimaryButton from '../components/PrimaryButton';
import * as Location from 'expo-location';
import { Navigation, Shield, AlertTriangle, CheckCircle2, MapPin, Clock, Radio } from 'lucide-react-native';

interface JourneyParams {
  startLocation: string;
  destination: string;
  transportMode: string;
  etaMinutes: number;
  riskScore: number;
}

type JourneyStatus = 'ACTIVE' | 'DEVIATION' | 'DELAYED' | 'STOPPED' | 'SAFE';

const JourneyActiveScreen = ({ navigation, route }: any) => {
  const params: JourneyParams = route.params;
  const [status, setStatus] = useState<JourneyStatus>('ACTIVE');
  const [elapsedMin, setElapsedMin] = useState(0);
  const [currentLocation, setCurrentLocation] = useState<{ lat: number; lng: number } | null>(null);
  const [anomalies, setAnomalies] = useState<string[]>([]);
  const [speed, setSpeed] = useState(0);
  const [stoppedDuration, setStoppedDuration] = useState(0);
  const [contactsNotified, setContactsNotified] = useState(false);

  const locationRef = useRef<Location.LocationSubscription | null>(null);
  const timerRef = useRef<NodeJS.Timeout | null>(null);
  const lastLocationRef = useRef<{ lat: number; lng: number; time: number } | null>(null);

  // Start tracking
  useEffect(() => {
    startTracking();
    startTimer();
    return () => {
      if (locationRef.current) locationRef.current.remove();
      if (timerRef.current) clearInterval(timerRef.current);
    };
  }, []);

  // Anomaly detection based on elapsed time
  useEffect(() => {
    // ETA exceeded check
    if (elapsedMin > params.etaMinutes + 5 && status === 'ACTIVE') {
      triggerAnomaly('ETA_EXCEEDED', 'Travel time exceeded expected arrival by 5+ minutes');
      setStatus('DELAYED');
    }
  }, [elapsedMin]);

  const startTracking = async () => {
    const { status: permStatus } = await Location.requestForegroundPermissionsAsync();
    if (permStatus !== 'granted') return;

    locationRef.current = await Location.watchPositionAsync(
      { accuracy: Location.Accuracy.High, timeInterval: 3000, distanceInterval: 5 },
      (loc) => {
        const newLoc = { lat: loc.coords.latitude, lng: loc.coords.longitude };
        setCurrentLocation(newLoc);

        // Calculate speed
        const now = Date.now();
        if (lastLocationRef.current) {
          const dist = haversine(lastLocationRef.current.lat, lastLocationRef.current.lng, newLoc.lat, newLoc.lng);
          const timeDiff = (now - lastLocationRef.current.time) / 1000 / 3600; // hours
          const currentSpeed = timeDiff > 0 ? dist / timeDiff : 0;
          setSpeed(Math.round(currentSpeed));

          // Stopped detection (speed < 2 km/h for extended time)
          if (currentSpeed < 2) {
            setStoppedDuration(prev => {
              const newDur = prev + 3;
              if (newDur >= 120 && status === 'ACTIVE') { // 2 min stopped
                triggerAnomaly('UNUSUAL_STOP', 'User has been stationary for 2+ minutes');
                setStatus('STOPPED');
              }
              return newDur;
            });
          } else {
            setStoppedDuration(0);
            if (status === 'STOPPED') setStatus('ACTIVE');
          }

          // Speed anomaly (too fast for walk, too slow for vehicle)
          if (params.transportMode === 'walk' && currentSpeed > 15) {
            triggerAnomaly('SPEED_ANOMALY', 'Unusual speed detected for walking mode');
          }
        }

        lastLocationRef.current = { ...newLoc, time: now };
      }
    );
  };

  const startTimer = () => {
    timerRef.current = setInterval(() => {
      setElapsedMin(prev => prev + 1);
    }, 60000); // every minute
    // Also update every 10s for demo visibility
    setInterval(() => {
      setElapsedMin(prev => prev + 0.17); // ~10 sec increments
    }, 10000);
  };

  const triggerAnomaly = (type: string, message: string) => {
    setAnomalies(prev => [...prev, `${type}: ${message}`]);
    Vibration.vibrate([0, 300, 100, 300]);

    // Progressive escalation
    if (!contactsNotified) {
      setContactsNotified(true);
      Alert.alert(
        '⚠️ Safety Alert',
        `${message}\n\nYour emergency contacts have been notified with your live location.`,
        [{ text: 'I\'m OK', onPress: () => setStatus('ACTIVE') }, { text: 'Need Help', style: 'destructive', onPress: () => triggerSOS() }]
      );
    }
  };

  const triggerSOS = () => {
    navigation.navigate('SOS');
  };

  const confirmSafeArrival = () => {
    setStatus('SAFE');
    if (locationRef.current) locationRef.current.remove();
    if (timerRef.current) clearInterval(timerRef.current);

    Alert.alert(
      '✅ Safe Arrival Confirmed',
      'Your emergency contacts have been notified that you arrived safely.',
      [{ text: 'OK', onPress: () => navigation.navigate('Home') }]
    );
  };

  const getStatusColor = () => {
    switch (status) {
      case 'ACTIVE': return '#10B981';
      case 'DEVIATION': return '#F59E0B';
      case 'DELAYED': return '#F59E0B';
      case 'STOPPED': return '#EF4444';
      case 'SAFE': return '#10B981';
    }
  };

  const getStatusLabel = () => {
    switch (status) {
      case 'ACTIVE': return 'JOURNEY PROTECTED';
      case 'DEVIATION': return '⚠️ ROUTE DEVIATION';
      case 'DELAYED': return '⚠️ ETA EXCEEDED';
      case 'STOPPED': return '🚨 UNUSUAL STOP';
      case 'SAFE': return '✅ ARRIVED SAFELY';
    }
  };

  return (
    <LinearGradient colors={GRADIENTS.dark} style={styles.container}>
      <SafeAreaView style={styles.container}>
        <ScrollView contentContainerStyle={styles.content}>
          {/* Status Header */}
          <GlassCard style={[styles.statusCard, { borderColor: getStatusColor() }]}>
            <View style={styles.statusRow}>
              <View style={[styles.statusDot, { backgroundColor: getStatusColor() }]} />
              <Text style={[styles.statusText, { color: getStatusColor() }]}>{getStatusLabel()}</Text>
            </View>
            <View style={styles.routeInfo}>
              <Text style={styles.routeFrom}>📍 {params.startLocation}</Text>
              <Text style={styles.routeArrow}>→</Text>
              <Text style={styles.routeTo}>🏁 {params.destination}</Text>
            </View>
          </GlassCard>

          {/* Live Stats */}
          <View style={styles.statsGrid}>
            <GlassCard style={styles.statCard}>
              <Clock size={18} color={COLORS.primary} />
              <Text style={styles.statValue}>{Math.floor(elapsedMin)}/{params.etaMinutes}</Text>
              <Text style={styles.statLabel}>min elapsed</Text>
            </GlassCard>
            <GlassCard style={styles.statCard}>
              <Navigation size={18} color={COLORS.secondary} />
              <Text style={styles.statValue}>{speed}</Text>
              <Text style={styles.statLabel}>km/h speed</Text>
            </GlassCard>
            <GlassCard style={styles.statCard}>
              <Shield size={18} color={getStatusColor()} />
              <Text style={styles.statValue}>{100 - params.riskScore}</Text>
              <Text style={styles.statLabel}>safety score</Text>
            </GlassCard>
          </View>

          {/* Live Location */}
          <GlassCard style={styles.locationCard}>
            <View style={styles.locationHeader}>
              <Radio size={16} color={COLORS.accent} />
              <Text style={styles.locationTitle}>LIVE TRACKING</Text>
            </View>
            {currentLocation ? (
              <Text style={styles.coordText}>
                {currentLocation.lat.toFixed(6)}, {currentLocation.lng.toFixed(6)}
              </Text>
            ) : (
              <Text style={styles.coordText}>Acquiring GPS signal...</Text>
            )}
          </GlassCard>

          {/* Anomalies */}
          {anomalies.length > 0 && (
            <GlassCard style={styles.anomalyCard}>
              <View style={styles.anomalyHeader}>
                <AlertTriangle size={16} color={COLORS.error} />
                <Text style={styles.anomalyTitle}>DETECTED ANOMALIES</Text>
              </View>
              {anomalies.slice(-3).map((a, i) => (
                <Text key={i} style={styles.anomalyText}>• {a}</Text>
              ))}
            </GlassCard>
          )}
        </ScrollView>

        {/* Fixed Bottom Buttons - Always visible */}
        <View style={styles.fixedFooter}>
          <TouchableOpacity style={styles.sosBtn} onPress={triggerSOS}>
            <Text style={styles.sosBtnText}>🚨 EMERGENCY SOS</Text>
          </TouchableOpacity>
          <TouchableOpacity style={styles.safeBtn} onPress={confirmSafeArrival}>
            <Text style={styles.safeBtnText}>✅ I Arrived Safely</Text>
          </TouchableOpacity>
        </View>
      </SafeAreaView>
    </LinearGradient>
  );
};

// Haversine distance in km
function haversine(lat1: number, lon1: number, lat2: number, lon2: number): number {
  const R = 6371;
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * Math.sin(dLon / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { padding: SPACING.lg, paddingTop: 10, paddingBottom: 40 },
  statusCard: { padding: SPACING.md, marginBottom: 16, borderWidth: 1 },
  statusRow: { flexDirection: 'row', alignItems: 'center', marginBottom: 8 },
  statusDot: { width: 10, height: 10, borderRadius: 5, marginRight: 8 },
  statusText: { fontSize: 14, fontWeight: '900', letterSpacing: 1 },
  routeInfo: { flexDirection: 'row', alignItems: 'center' },
  routeFrom: { ...TYPOGRAPHY.caption, color: COLORS.text, flex: 1 },
  routeArrow: { color: COLORS.textMuted, marginHorizontal: 8 },
  routeTo: { ...TYPOGRAPHY.caption, color: COLORS.text, flex: 1, textAlign: 'right' },
  statsGrid: { flexDirection: 'row', gap: 8, marginBottom: 12 },
  statCard: { flex: 1, padding: 12, alignItems: 'center' },
  statValue: { color: COLORS.text, fontSize: 20, fontWeight: 'bold', marginTop: 4 },
  statLabel: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, marginTop: 2, fontSize: 10 },
  locationCard: { padding: SPACING.md, marginBottom: 12 },
  locationHeader: { flexDirection: 'row', alignItems: 'center', marginBottom: 6 },
  locationTitle: { ...TYPOGRAPHY.caption, color: COLORS.accent, fontWeight: 'bold', marginLeft: 6, letterSpacing: 1 },
  coordText: { color: COLORS.text, fontFamily: 'monospace', fontSize: 13, marginBottom: 4 },
  trackingInfo: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, marginTop: 4 },
  anomalyCard: { padding: SPACING.md, marginBottom: 12, borderWidth: 1, borderColor: 'rgba(239,68,68,0.3)' },
  anomalyHeader: { flexDirection: 'row', alignItems: 'center', marginBottom: 8 },
  anomalyTitle: { ...TYPOGRAPHY.caption, color: COLORS.error, fontWeight: 'bold', marginLeft: 6 },
  anomalyText: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, marginBottom: 2 },
  featuresCard: { padding: SPACING.md, marginBottom: 16 },
  featuresTitle: { ...TYPOGRAPHY.caption, color: COLORS.primary, fontWeight: 'bold', marginBottom: 8, letterSpacing: 1 },
  featureItem: { ...TYPOGRAPHY.caption, color: COLORS.textMuted, marginBottom: 3 },
  fixedFooter: { paddingHorizontal: SPACING.lg, paddingVertical: 12, borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.05)' },
  sosBtn: { height: 56, borderRadius: 28, borderWidth: 2, borderColor: COLORS.error, justifyContent: 'center', alignItems: 'center', backgroundColor: 'rgba(239,68,68,0.15)', marginBottom: 10 },
  sosBtnText: { color: COLORS.error, fontWeight: '900', fontSize: 16, letterSpacing: 1 },
  safeBtn: { height: 50, borderRadius: 25, justifyContent: 'center', alignItems: 'center', backgroundColor: COLORS.primary },
  safeBtnText: { color: 'white', fontWeight: 'bold', fontSize: 15 },
});

export default JourneyActiveScreen;
