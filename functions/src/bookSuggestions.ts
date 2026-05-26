import * as admin from "firebase-admin";
import { db } from "./firebaseAdmin";
import {
  hoursSince,
  MIN_BOOK_MATCH_SCORE,
  scoreBookCandidate,
  SUGGESTION_COOLDOWN_HOURS,
  UserSuggestionProfile,
} from "./suggestionUtils";

interface BookSuggestionUser extends UserSuggestionProfile {
  lastBookSuggestionAt?: admin.firestore.Timestamp;
  lastBookSuggestionBookId?: string;
}

interface BookCandidate {
  id: string;
  ownerId: string;
  title: string;
  genre: string;
  language: string;
  city: string;
  neighborhood: string;
  createdAt: admin.firestore.Timestamp;
  score: number;
}

async function findBestBook(
  user: BookSuggestionUser,
): Promise<BookCandidate | null> {
  const city = user.city?.trim();
  if (!city) return null;
  if (user.languages.length === 0) return null;

  const booksSnap = await db
    .collection("books")
    .where("isAvailable", "==", true)
    .where("location.city", "==", city)
    .orderBy("createdAt", "desc")
    .limit(80)
    .get();

  let best: BookCandidate | null = null;

  for (const doc of booksSnap.docs) {
    const data = doc.data();
    const location = (data.location ?? {}) as Record<string, string>;
    const candidate: Omit<BookCandidate, "score"> = {
      id: doc.id,
      ownerId: data.ownerId as string,
      title: (data.title as string) ?? "Book",
      genre: (data.genre as string) ?? "",
      language: (data.language as string) ?? "",
      city: location.city ?? "",
      neighborhood: location.neighborhood ?? city,
      createdAt: data.createdAt as admin.firestore.Timestamp,
    };

    if (user.lastBookSuggestionBookId === candidate.id) continue;

    const score = scoreBookCandidate(candidate, user);
    if (score < MIN_BOOK_MATCH_SCORE) continue;

    if (!best || score > best.score) {
      best = { ...candidate, score };
    } else if (score === best.score) {
      if (candidate.createdAt.toMillis() > best.createdAt.toMillis()) {
        best = { ...candidate, score };
      }
    }
  }

  return best;
}

async function createBookSuggestionNotification(
  user: BookSuggestionUser,
  book: BookCandidate,
): Promise<void> {
  const neighborhood =
    book.neighborhood.trim() || book.city.trim() || "your area";
  const title = "📚 New book near you!";
  const body = `"${book.title}" available in ${neighborhood} - matches your interests`;

  const notifRef = db.collection("notifications").doc();
  const now = admin.firestore.Timestamp.now();

  await notifRef.set({
    id: notifRef.id,
    userId: user.uid,
    type: "book_suggestion",
    title,
    body,
    data: { bookId: book.id },
    isRead: false,
    createdAt: now,
    senderName: "Ketabna",
  });

  await db.collection("users").doc(user.uid).update({
    lastBookSuggestionAt: now,
    lastBookSuggestionBookId: book.id,
  });
}

export async function processUserBookSuggestion(
  userId: string,
  userData: admin.firestore.DocumentData,
): Promise<"sent" | "skipped" | "no_match"> {
  const user: BookSuggestionUser = {
    uid: userId,
    city: userData.city as string | undefined,
    neighborhood: userData.neighborhood as string | undefined,
    favoriteGenres: (userData.favoriteGenres as string[]) ?? [],
    languages: (userData.languages as string[]) ?? [],
    lastBookSuggestionAt: userData.lastBookSuggestionAt as
      | admin.firestore.Timestamp
      | undefined,
    lastBookSuggestionBookId: userData.lastBookSuggestionBookId as
      | string
      | undefined,
  };

  if (!user.city?.trim()) return "skipped";
  if (user.languages.length === 0) return "skipped";

  if (hoursSince(user.lastBookSuggestionAt) < SUGGESTION_COOLDOWN_HOURS) {
    return "skipped";
  }

  const best = await findBestBook(user);
  if (!best) return "no_match";

  await createBookSuggestionNotification(user, best);
  return "sent";
}

export async function runDailyBookSuggestions(): Promise<{
  processed: number;
  sent: number;
  skipped: number;
  noMatch: number;
  errors: number;
}> {
  const stats = { processed: 0, sent: 0, skipped: 0, noMatch: 0, errors: 0 };

  let lastDoc: admin.firestore.DocumentSnapshot | undefined;
  const pageSize = 50;

  while (true) {
    let query = db
      .collection("users")
      .orderBy(admin.firestore.FieldPath.documentId())
      .limit(pageSize);
    if (lastDoc) query = query.startAfter(lastDoc);

    const page = await query.get();
    if (page.empty) break;

    for (const doc of page.docs) {
      stats.processed++;
      try {
        const result = await processUserBookSuggestion(doc.id, doc.data());
        if (result === "sent") stats.sent++;
        else if (result === "skipped") stats.skipped++;
        else stats.noMatch++;
      } catch (err) {
        stats.errors++;
        console.error(`Book suggestion failed for ${doc.id}:`, err);
      }
    }

    lastDoc = page.docs[page.docs.length - 1];
    if (page.size < pageSize) break;
  }

  return stats;
}
