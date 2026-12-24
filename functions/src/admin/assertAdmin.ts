// Backend security: active admin authorization guard.
import {getFirestore} from "firebase-admin/firestore";
import {HttpsError} from "firebase-functions/v2/https";

type AuthContext = {
  uid: string;
  token?: Record<string, unknown>;
};

export async function assertAdmin(auth: AuthContext | undefined): Promise<string> {
  if (!auth?.uid) {
    throw new HttpsError("unauthenticated", "You must be signed in.");
  }

  const adminSnapshot = await getFirestore()
    .collection("admins")
    .doc(auth.uid)
    .get();

  if (!adminSnapshot.exists) {
    throw new HttpsError("permission-denied", "Admin access is required.");
  }

  const data = adminSnapshot.data();
  if (data?.role !== "admin" || data?.isActive !== true) {
    throw new HttpsError("permission-denied", "Admin access is not active.");
  }

  return auth.uid;
}
