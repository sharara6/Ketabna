import { admin } from "./firebaseAdmin";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { logger } from "firebase-functions";
import { runDailyBookSuggestions } from "./bookSuggestions";
import { runDailyClubSuggestions } from "./clubSuggestions";

export {
  testNotification,
  testNotificationsHttp,
  testNotifSwapRequest,
  testNotifSwapAccepted,
  testNotifSwapDeclined,
  testNotifSwapCompleted,
  testNotifNewMessage,
  testNotifNewDiscussion,
  testNotifNewReply,
  testNotifBookSuggestion,
  testNotifClubSuggestion,
} from "./testNotifications";

/**
 * Daily at 6:00 PM Cairo time — book + club suggestions (separate 24h cooldowns).
 */
export const sendDailyBookSuggestions = onSchedule(
  {
    schedule: "0 18 * * *",
    timeZone: "Africa/Cairo",
    memory: "512MiB",
    timeoutSeconds: 540,
  },
  async () => {
    logger.info("Starting daily book suggestions…");
    const bookStats = await runDailyBookSuggestions();
    logger.info("Daily book suggestions complete", bookStats);

    logger.info("Starting daily club suggestions…");
    const clubStats = await runDailyClubSuggestions();
    logger.info("Daily club suggestions complete", clubStats);
  },
);

/**
 * Sends FCM push when any notification doc is created (including book_suggestion).
 */
export const sendPushOnNotification = onDocumentCreated(
  "notifications/{notificationId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;

    const n = snap.data();
    const userId = n.userId as string | undefined;
    if (!userId) return;

    const userSnap = await admin.firestore().collection("users").doc(userId).get();
    const token = userSnap.data()?.fcmToken as string | undefined;
    if (!token) {
      logger.debug("No FCM token for user", userId);
      return;
    }

    const data = (n.data ?? {}) as Record<string, unknown>;
    const fcmData: Record<string, string> = {
      type: String(n.type ?? ""),
    };
    for (const [key, value] of Object.entries(data)) {
      if (value != null) fcmData[key] = String(value);
    }

    try {
      await admin.messaging().send({
        token,
        notification: {
          title: String(n.title ?? ""),
          body: String(n.body ?? ""),
        },
        data: fcmData,
        android: {
          notification: { channelId: "ketabna_general" },
        },
      });
      logger.info("Push sent", { userId, type: n.type });
    } catch (err) {
      logger.error("FCM send failed", { userId, err });
    }
  },
);
