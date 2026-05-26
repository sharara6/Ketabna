import * as admin from "firebase-admin";
import { db } from "./firebaseAdmin";
import {
  hoursSince,
  loadClubGenres,
  loadSwapGenres,
  MIN_MATCH_SCORE,
  scoreGenreAndLanguage,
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

function scoreBook(
  book: Omit<BookCandidate, "score">,
  user: BookSuggestionUser,
  swapGenres: Set<string>,
  clubGenres: Set<string>,
): number {
  if (book.ownerId === user.uid) return 0;

  let score = scoreGenreAndLanguage(
    book.genre,
    book.language,
    user,
    swapGenres,
    clubGenres,
  );

  const userCity = (user.city ?? "").trim().toLowerCase();
  const bookCity = book.city.trim().toLowerCase();
  if (userCity && bookCity && userCity === bookCity) score += 6;

  const userHood = (user.neighborhood ?? "").trim().toLowerCase();
  const bookHood = book.neighborhood.trim().toLowerCase();
  if (userHood && bookHood && userHood === bookHood) score += 20;

  const ageDays =
    (Date.now() - book.createdAt.toDate().getTime()) / (1000 * 60 * 60 * 24);
  if (ageDays <= 7) score += 5;

  return score;
}

async function findBestBook(
  user: BookSuggestionUser,
  swapGenres: Set<string>,
  clubGenres: Set<string>,
): Promise<BookCandidate | null> {
  const city = user.city?.trim();
  if (!city) return null;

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

    const score = scoreBook(candidate, user, swapGenres, clubGenres);
    if (score < MIN_MATCH_SCORE) continue;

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
  if (user.favoriteGenres.length === 0) return "skipped";

  if (hoursSince(user.lastBookSuggestionAt) < SUGGESTION_COOLDOWN_HOURS) {
    return "skipped";
  }

  const [swapGenres, clubGenres] = await Promise.all([
    loadSwapGenres(userId),
    loadClubGenres(userId),
  ]);

  const best = await findBestBook(user, swapGenres, clubGenres);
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
