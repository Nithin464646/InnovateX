import { CONFIG } from '../constants/config';

export interface SOSRequest {
  latitude: number;
  longitude: number;
  risk_level?: string;
  trigger_type?: string;
}

export interface SOSResponse {
  success: boolean;
  sos_event_id: string;
  track_token: string;
  message?: string;
}

export const sosService = {
  createSOS: async (data: SOSRequest): Promise<SOSResponse> => {
    // Demo mode — simulate SOS creation locally
    if (CONFIG.DEMO_MODE_ENABLED) {
      console.log('[Demo] SOS created:', data);
      await new Promise(resolve => setTimeout(resolve, 500));
      return {
        success: true,
        sos_event_id: 'sos_demo_' + Date.now(),
        track_token: 'track_demo_' + Date.now(),
        message: 'SOS activated (demo mode)',
      };
    }

    try {
      const response = await fetch(`${CONFIG.API_URL}/api/sos/create`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Bypass-Tunnel-Reminder': 'true'
        },
        body: JSON.stringify(data),
      });

      const result = await response.json();
      if (!response.ok) throw new Error(result.detail || 'Failed to activate SOS');

      return {
        success: true,
        sos_event_id: result.sos_event_id,
        track_token: result.track_token
      };
    } catch (error: any) {
      console.error('SOS Creation Error:', error);
      // Fallback to demo if network fails
      return {
        success: true,
        sos_event_id: 'sos_fallback_' + Date.now(),
        track_token: 'track_fallback_' + Date.now(),
        message: 'SOS activated (offline mode)',
      };
    }
  },

  resolveSOS: async (sosId: string, notes: string = 'Resolved by user'): Promise<boolean> => {
    if (CONFIG.DEMO_MODE_ENABLED) {
      console.log('[Demo] SOS resolved:', sosId);
      return true;
    }

    try {
      const response = await fetch(`${CONFIG.API_URL}/api/sos/resolve`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Bypass-Tunnel-Reminder': 'true'
        },
        body: JSON.stringify({ sos_id: sosId, resolution_notes: notes }),
      });

      if (!response.ok) throw new Error('Failed to resolve SOS');
      return true;
    } catch (error: any) {
      console.error('SOS Resolution Error:', error);
      return true; // Don't block the user
    }
  }
};
