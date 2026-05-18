/**
 * SafeGuard — Emergency Recorder Service
 * Tracks live location when SOS is triggered.
 * On resolve: shares location evidence with emergency contacts.
 */

import * as Location from 'expo-location';
import * as Sharing from 'expo-sharing';
import * as FileSystem from 'expo-file-system';

export interface LocationPing {
  latitude: number;
  longitude: number;
  timestamp: string;
  accuracy: number | null;
}

let locationWatcher: Location.LocationSubscription | null = null;
let locationPings: LocationPing[] = [];
let isActive: boolean = false;
let startTime: number = 0;
let evidenceFileUri: string | null = null;

/**
 * Start emergency — called when SOS is triggered.
 * Begins live location tracking every 3 seconds.
 */
export async function startEmergency(onLocationUpdate?: (ping: LocationPing) => void): Promise<boolean> {
  if (isActive) return true;
  isActive = true;
  locationPings = [];
  startTime = Date.now();

  // Start live location tracking (every 3 seconds)
  try {
    const { status } = await Location.requestForegroundPermissionsAsync();
    if (status === 'granted') {
      locationWatcher = await Location.watchPositionAsync(
        {
          accuracy: Location.Accuracy.BestForNavigation,
          timeInterval: 3000,
          distanceInterval: 5,
        },
        (location) => {
          const ping: LocationPing = {
            latitude: location.coords.latitude,
            longitude: location.coords.longitude,
            timestamp: new Date().toISOString(),
            accuracy: location.coords.accuracy,
          };
          locationPings.push(ping);
          if (onLocationUpdate) onLocationUpdate(ping);
        }
      );
      console.log('[Emergency] Live location tracking active');
    }
  } catch (error) {
    console.log('[Emergency] Location failed:', error);
  }

  return true;
}

/**
 * Stop emergency — called when user is safe.
 * Saves location evidence to a file.
 */
export async function stopEmergency(): Promise<{
  audioUri: string | null;
  locationHistory: LocationPing[];
  durationSec: number;
}> {
  isActive = false;
  const duration = Math.round((Date.now() - startTime) / 1000);

  // Stop location
  if (locationWatcher) {
    locationWatcher.remove();
    locationWatcher = null;
  }

  // Save evidence to file
  try {
    const evidence = {
      type: 'SafeGuard SOS Evidence',
      startTime: new Date(startTime).toISOString(),
      endTime: new Date().toISOString(),
      durationSeconds: duration,
      locationPings: locationPings,
      totalPings: locationPings.length,
    };
    const fileUri = FileSystem.documentDirectory + `sos_evidence_${Date.now()}.json`;
    await FileSystem.writeAsStringAsync(fileUri, JSON.stringify(evidence, null, 2));
    evidenceFileUri = fileUri;
    console.log(`[Emergency] Evidence saved: ${fileUri}`);
  } catch (e) {
    console.log('[Emergency] Evidence save error:', e);
  }

  console.log(`[Emergency] Stopped — ${duration}s, ${locationPings.length} location pings`);

  return {
    audioUri: evidenceFileUri,
    locationHistory: [...locationPings],
    durationSec: duration,
  };
}

/**
 * Share evidence with emergency contacts via system share sheet.
 */
export async function shareEvidence(): Promise<boolean> {
  if (!evidenceFileUri) {
    console.log('[Emergency] No evidence to share');
    return false;
  }
  try {
    const available = await Sharing.isAvailableAsync();
    if (available) {
      await Sharing.shareAsync(evidenceFileUri, {
        mimeType: 'application/json',
        dialogTitle: 'Share SOS Evidence with Emergency Contacts',
      });
      return true;
    }
    return false;
  } catch (error) {
    console.error('[Emergency] Share failed:', error);
    return false;
  }
}

/**
 * Get all location pings collected during emergency.
 */
export function getLocationHistory(): LocationPing[] {
  return [...locationPings];
}

/**
 * Check if emergency is active.
 */
export function isRecording(): boolean {
  return isActive;
}
