import { Platform } from 'react-native';

// Use the deployed Railway backend since physical devices can't reach localhost.
// If Railway is down, the app will fall back to offline/demo mode.
const RAILWAY_URL = 'https://innovate-x-production.up.railway.app';
const LOCAL_URL = Platform.OS === 'android' ? 'http://10.0.2.2:8000' : 'http://localhost:8000';

// Always use Railway for physical devices (Expo Go), local for emulators
const API_BASE_URL = process.env.EXPO_PUBLIC_API_URL || RAILWAY_URL;


export const CONFIG = {
  API_URL: API_BASE_URL,
  AUTH_ENDPOINTS: {
    SIGNUP: `${API_BASE_URL}/api/auth/signup`,
    LOGIN: `${API_BASE_URL}/api/auth/login`,
  },
  // Enable offline/demo mode if backend is unreachable
  DEMO_MODE_ENABLED: true,
};
