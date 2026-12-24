// Admin authentication: sign-in flow and active admin verification.
import {
  User,
  onAuthStateChanged,
  signInWithEmailAndPassword,
  signOut,
} from "@firebase/auth";
import {doc, getDoc} from "@firebase/firestore";

import {auth, firestore} from "./config";

export function loginWithEmailPassword(email: string, password: string) {
  return signInWithEmailAndPassword(auth, email.trim(), password);
}

export function logout() {
  return signOut(auth);
}

export function getCurrentUser(): User | null {
  return auth.currentUser;
}

export function listenToAuthState(callback: (user: User | null) => void) {
  return onAuthStateChanged(auth, callback);
}

export async function isCurrentUserAdmin(user = auth.currentUser): Promise<boolean> {
  if (!user) return false;

  try {
    const snapshot = await getDoc(doc(firestore, "admins", user.uid));
    if (!snapshot.exists()) return false;

    const data = snapshot.data();
    return data.role === "admin" && data.isActive === true;
  } catch {
    return false;
  }
}
