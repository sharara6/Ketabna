import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";
import { logger } from "firebase-functions";
import { admin, db } from "./firebaseAdmin";

/** Bound to HTTP test functions — set via `firebase functions:secrets:set NOTIFICATION_TEST_SECRET`. */
export const notificationTestSecret = defineSecret("NOTIFICATION_TEST_SECRET");

const httpTestOptions = {
  cors: true,
  secrets: [notificationTestSecret],
};

export const NOTIFICATION_TEST_TYPES = [
  "swap_request",
  "swap_accepted",
  "swap_declined",
  "swap_completed",
  "new_message",
  "new_discussion",
  "new_reply",
  "book_suggestion",
  "club_suggestion",
] as const;

export type NotificationTestType = (typeof NOTIFICATION_TEST_TYPES)[number];

export interface TestNotificationInput {
  userId: string;
  requestId?: string;
  conversationId?: string;
  bookId?: string;
  clubId?: string;
  discussionId?: string;
  bookTitle?: string;
  neighborhood?: string;
}

export interface TestNotificationResult {
  notificationId: string;
  type: NotificationTestType;
  userId: string;
  title: string;
  body: string;
  data: Record<string, string>;
  resolvedIds: Record<string, string | null>;
}

function isTestType(value: string): value is NotificationTestType {
  return (NOTIFICATION_TEST_TYPES as readonly string[]).includes(value);
}

function getTestSecret(): string {
  if (process.env.FUNCTIONS_EMULATOR === "true") {
    return (
      process.env.NOTIFICATION_TEST_SECRET ??
      notificationTestSecret.value() ??
      "local-test-secret"
    );
  }
  return notificationTestSecret.value();
}

function assertCallableAuth(
  auth: { uid: string } | undefined,
  targetUserId: string,
): void {
  if (!auth?.uid) {
    throw new HttpsError(
      "unauthenticated",
      "Sign in and call as the recipient user, or use the HTTP test endpoint with NOTIFICATION_TEST_SECRET.",
    );
  }
  if (auth.uid !== targetUserId) {
    throw new HttpsError(
      "permission-denied",
      "You can only send test notifications to your own userId.",
    );
  }
}

function assertHttpSecret(provided: string | undefined): void {
  const expected = getTestSecret();
  if (!provided || provided !== expected) {
    throw new HttpsError("permission-denied", "Invalid test secret.");
  }
}

async function firstDocId(
  query: admin.firestore.Query,
): Promise<string | null> {
  const snap = await query.limit(1).get();
  return snap.empty ? null : snap.docs[0].id;
}

async function resolveIds(
  userId: string,
  input: TestNotificationInput,
): Promise<Record<string, string | null>> {
  const resolved: Record<string, string | null> = {
    requestId: input.requestId ?? null,
    conversationId: input.conversationId ?? null,
    bookId: input.bookId ?? null,
    clubId: input.clubId ?? null,
    discussionId: input.discussionId ?? null,
  };

  if (!resolved.requestId) {
    resolved.requestId =
      (await firstDocId(
        db.collection("swapRequests").where("ownerId", "==", userId),
      )) ??
      (await firstDocId(
        db.collection("swapRequests").where("requesterId", "==", userId),
      ));
  }

  if (!resolved.conversationId) {
    resolved.conversationId = await firstDocId(
      db
        .collection("conversations")
        .where("participantIds", "array-contains", userId),
    );
  }

  if (!resolved.bookId) {
    const userSnap = await db.collection("users").doc(userId).get();
    const city = userSnap.data()?.city as string | undefined;
    if (city) {
      const books = await db
        .collection("books")
        .where("isAvailable", "==", true)
        .where("location.city", "==", city)
        .orderBy("createdAt", "desc")
        .limit(5)
        .get();
      const other = books.docs.find((d) => d.data().ownerId !== userId);
      resolved.bookId = other?.id ?? books.docs[0]?.id ?? null;
    }
  }

  if (!resolved.clubId) {
    resolved.clubId = await firstDocId(
      db.collection("bookClubs").where("memberIds", "array-contains", userId),
    );
  }

  if (!resolved.discussionId && resolved.clubId) {
    resolved.discussionId = await firstDocId(
      db.collection("discussions").where("clubId", "==", resolved.clubId),
    );
  }

  return resolved;
}

function buildNotification(
  type: NotificationTestType,
  userId: string,
  ids: Record<string, string | null>,
  extras: { bookTitle?: string; neighborhood?: string },
): { title: string; body: string; data: Record<string, string>; senderName?: string } {
  const bookTitle = extras.bookTitle ?? "Test Book";
  const neighborhood = extras.neighborhood ?? "Maadi";
  const sender = "Test User";

  switch (type) {
    case "swap_request":
      return {
        title: "New swap request",
        body: `${sender} wants to swap for your "${bookTitle}"`,
        data: { requestId: ids.requestId ?? "test-request-id" },
        senderName: sender,
      };
    case "swap_accepted":
      return {
        title: "Swap accepted! 🎉",
        body: `${sender} accepted your request for "${bookTitle}"`,
        data: {
          requestId: ids.requestId ?? "test-request-id",
          conversationId: ids.conversationId ?? "test-conversation-id",
        },
        senderName: sender,
      };
    case "swap_declined":
      return {
        title: "Swap request declined",
        body: `${sender} declined your request for "${bookTitle}"`,
        data: { requestId: ids.requestId ?? "test-request-id" },
        senderName: sender,
      };
    case "swap_completed":
      return {
        title: "Swap completed! ✅",
        body: `Your swap of "${bookTitle}" with ${sender} is complete.`,
        data: { requestId: ids.requestId ?? "test-request-id" },
        senderName: sender,
      };
    case "new_message":
      return {
        title: sender,
        body: "This is a test message notification 👋",
        data: { conversationId: ids.conversationId ?? "test-conversation-id" },
        senderName: sender,
      };
    case "new_discussion":
      return {
        title: "New discussion in Test Club",
        body: `${sender}: What did you think of chapter 3?`,
        data: {
          clubId: ids.clubId ?? "test-club-id",
          discussionId: ids.discussionId ?? "test-discussion-id",
        },
        senderName: sender,
      };
    case "new_reply":
      return {
        title: `${sender} replied`,
        body: "Great point — I agree with your take!",
        data: {
          clubId: ids.clubId ?? "test-club-id",
          discussionId: ids.discussionId ?? "test-discussion-id",
        },
        senderName: sender,
      };
    case "book_suggestion":
      return {
        title: "📚 New book near you!",
        body: `"${bookTitle}" available in ${neighborhood} - matches your interests`,
        data: { bookId: ids.bookId ?? "test-book-id" },
        senderName: "Ketabna",
      };
    case "club_suggestion":
      return {
        title: "📖 Book club for you!",
        body: `"Test Book Club" matches clubs you enjoy — tap to explore`,
        data: { clubId: ids.clubId ?? "test-club-id" },
        senderName: "Ketabna",
      };
  }
}

async function resolvePublicClubForSuggestion(
  userId: string,
): Promise<string | null> {
  const snap = await db
    .collection("bookClubs")
    .where("isPrivate", "==", false)
    .orderBy("lastActivityAt", "desc")
    .limit(20)
    .get();
  for (const doc of snap.docs) {
    const memberIds = (doc.data().memberIds as string[]) ?? [];
    if (!memberIds.includes(userId)) return doc.id;
  }
  return null;
}

export async function sendTestNotification(
  type: NotificationTestType,
  input: TestNotificationInput,
): Promise<TestNotificationResult> {
  const userId = input.userId?.trim();
  if (!userId) {
    throw new HttpsError("invalid-argument", "userId is required.");
  }

  let resolvedIds = await resolveIds(userId, input);
  if (type === "club_suggestion" && !input.clubId) {
    const publicClubId = await resolvePublicClubForSuggestion(userId);
    if (publicClubId) {
      resolvedIds = { ...resolvedIds, clubId: publicClubId };
    }
  }
  const payload = buildNotification(type, userId, resolvedIds, {
    bookTitle: input.bookTitle,
    neighborhood: input.neighborhood,
  });

  const ref = db.collection("notifications").doc();
  const now = admin.firestore.Timestamp.now();

  await ref.set({
    id: ref.id,
    userId,
    type,
    title: payload.title,
    body: payload.body,
    data: payload.data,
    isRead: false,
    createdAt: now,
    senderName: payload.senderName ?? null,
    isTest: true,
  });

  logger.info("Test notification created", {
    notificationId: ref.id,
    type,
    userId,
    data: payload.data,
  });

  return {
    notificationId: ref.id,
    type,
    userId,
    title: payload.title,
    body: payload.body,
    data: payload.data,
    resolvedIds,
  };
}

/** Callable: send any notification type to yourself (must be signed in). */
export const testNotification = onCall(
  { cors: true },
  async (request) => {
    const data = (request.data ?? {}) as Record<string, unknown>;
    const userId = (data.userId as string) ?? request.auth?.uid;
    if (!userId) {
      throw new HttpsError("invalid-argument", "userId is required.");
    }
    assertCallableAuth(request.auth, userId);

    const type = data.type as string;
    if (!type || !isTestType(type)) {
      throw new HttpsError(
        "invalid-argument",
        `type must be one of: ${NOTIFICATION_TEST_TYPES.join(", ")}`,
      );
    }

    return sendTestNotification(type, {
      userId,
      requestId: data.requestId as string | undefined,
      conversationId: data.conversationId as string | undefined,
      bookId: data.bookId as string | undefined,
      clubId: data.clubId as string | undefined,
      discussionId: data.discussionId as string | undefined,
      bookTitle: data.bookTitle as string | undefined,
      neighborhood: data.neighborhood as string | undefined,
    });
  },
);

function parseHttpBody(req: {
  method?: string;
  body?: unknown;
  query: Record<string, unknown>;
}): Record<string, unknown> {
  if (req.method === "GET") return req.query;
  const body = req.body;
  if (body && typeof body === "object") return body as Record<string, unknown>;
  return req.query;
}

/** HTTP: send test notifications via curl (requires secret). */
export const testNotificationsHttp = onRequest(
  httpTestOptions,
  async (req, res) => {
    try {
      const params = parseHttpBody(req);
      const secret = (params.secret as string) ?? (req.headers["x-test-secret"] as string);
      assertHttpSecret(secret);

      const type = String(params.type ?? "");
      if (!isTestType(type)) {
        res.status(400).json({
          error: `type is required. Use one of: ${NOTIFICATION_TEST_TYPES.join(", ")}`,
        });
        return;
      }

      const userId = String(params.userId ?? "");
      if (!userId) {
        res.status(400).json({ error: "userId is required." });
        return;
      }

      const result = await sendTestNotification(type, {
        userId,
        requestId: params.requestId as string | undefined,
        conversationId: params.conversationId as string | undefined,
        bookId: params.bookId as string | undefined,
        clubId: params.clubId as string | undefined,
        discussionId: params.discussionId as string | undefined,
        bookTitle: params.bookTitle as string | undefined,
        neighborhood: params.neighborhood as string | undefined,
      });

      res.status(200).json({ ok: true, ...result });
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      logger.error("testNotificationsHttp failed", err);
      res.status(500).json({ ok: false, error: message });
    }
  },
);

/** Per-type HTTP shortcuts (same secret + userId; optional IDs in query/body). */
function perTypeHttpHandler(type: NotificationTestType) {
  return onRequest(httpTestOptions, async (req, res) => {
    try {
      const params = parseHttpBody(req);
      const secret = (params.secret as string) ?? (req.headers["x-test-secret"] as string);
      assertHttpSecret(secret);

      const userId = String(params.userId ?? "");
      if (!userId) {
        res.status(400).json({ error: "userId is required." });
        return;
      }

      const result = await sendTestNotification(type, {
        userId,
        requestId: params.requestId as string | undefined,
        conversationId: params.conversationId as string | undefined,
        bookId: params.bookId as string | undefined,
        clubId: params.clubId as string | undefined,
        discussionId: params.discussionId as string | undefined,
        bookTitle: params.bookTitle as string | undefined,
        neighborhood: params.neighborhood as string | undefined,
      });

      res.status(200).json({ ok: true, ...result });
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      res.status(500).json({ ok: false, error: message });
    }
  });
}

export const testNotifSwapRequest = perTypeHttpHandler("swap_request");
export const testNotifSwapAccepted = perTypeHttpHandler("swap_accepted");
export const testNotifSwapDeclined = perTypeHttpHandler("swap_declined");
export const testNotifSwapCompleted = perTypeHttpHandler("swap_completed");
export const testNotifNewMessage = perTypeHttpHandler("new_message");
export const testNotifNewDiscussion = perTypeHttpHandler("new_discussion");
export const testNotifNewReply = perTypeHttpHandler("new_reply");
export const testNotifBookSuggestion = perTypeHttpHandler("book_suggestion");
export const testNotifClubSuggestion = perTypeHttpHandler("club_suggestion");
