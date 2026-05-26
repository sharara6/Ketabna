import * as admin from "firebase-admin";

/** Must run before any module calls `admin.firestore()` at load time. */
if (!admin.apps.length) {
  admin.initializeApp();
}

export { admin };
export const db = admin.firestore();
