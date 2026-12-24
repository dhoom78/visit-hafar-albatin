// Admin dashboard Firebase: app, Firestore, Auth, and Functions setup.
import {initializeApp} from "@firebase/app";
import {getAuth} from "@firebase/auth";
import {getFirestore} from "@firebase/firestore";
import {getFunctions} from "@firebase/functions";
import {getStorage} from "@firebase/storage";

const requiredEnv = (key: string): string => {
  const value = import.meta.env[key] as string | undefined;
  if (!value) {
    throw new Error(`Missing required environment variable: ${key}`);
  }
  return value;
};

export const firebaseApp = initializeApp({
  apiKey: requiredEnv("VITE_FIREBASE_API_KEY"),
  authDomain: requiredEnv("VITE_FIREBASE_AUTH_DOMAIN"),
  projectId: requiredEnv("VITE_FIREBASE_PROJECT_ID"),
  storageBucket: requiredEnv("VITE_FIREBASE_STORAGE_BUCKET"),
  messagingSenderId: requiredEnv("VITE_FIREBASE_MESSAGING_SENDER_ID"),
  appId: requiredEnv("VITE_FIREBASE_APP_ID"),
});

export const auth = getAuth(firebaseApp);
export const firestore = getFirestore(firebaseApp);
export const storage = getStorage(firebaseApp);
export const functions = getFunctions(
  firebaseApp,
  (import.meta.env.VITE_FIREBASE_FUNCTIONS_REGION as string | undefined) ??
    "me-central1",
);

export const publicAppUrl =
  (import.meta.env.VITE_PUBLIC_APP_URL as string | undefined) ?? "/";
