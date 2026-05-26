import { admin, db } from "./firebaseAdmin";

export const MIN_MATCH_SCORE = 18;
export const SUGGESTION_COOLDOWN_HOURS = 24;

export interface UserSuggestionProfile {
  uid: string;
  city?: string;
  neighborhood?: string;
  favoriteGenres: string[];
  languages: string[];
}

export function hoursSince(ts: admin.firestore.Timestamp | undefined): number {
  if (!ts) return Number.POSITIVE_INFINITY;
  return (Date.now() - ts.toDate().getTime()) / (1000 * 60 * 60);
}

export async function loadSwapGenres(userId: string): Promise<Set<string>> {
  const genres = new Set<string>();
  const statuses = ["completed", "accepted"];

  for (const field of ["requesterId", "ownerId"] as const) {
    const snap = await db
      .collection("swapRequests")
      .where(field, "==", userId)
      .orderBy("createdAt", "desc")
      .limit(40)
      .get();

    for (const doc of snap.docs) {
      const data = doc.data();
      const status = data.status as string | undefined;
      if (!status || !statuses.includes(status)) continue;
      const bookIds = [
        data.requestedBookId as string | undefined,
        data.offeredBookId as string | undefined,
      ].filter(Boolean) as string[];

      for (const bookId of bookIds) {
        const bookSnap = await db.collection("books").doc(bookId).get();
        const genre = bookSnap.data()?.genre as string | undefined;
        if (genre) genres.add(genre);
      }
    }
  }
  return genres;
}

export async function loadClubGenres(userId: string): Promise<Set<string>> {
  const genres = new Set<string>();
  const snap = await db
    .collection("bookClubs")
    .where("memberIds", "array-contains", userId)
    .limit(20)
    .get();

  for (const doc of snap.docs) {
    const genre = doc.data().genre as string | undefined;
    if (genre && genre.length > 0) genres.add(genre);
  }
  return genres;
}

/** Shared genre + language scoring (books and clubs). */
export function scoreGenreAndLanguage(
  genre: string,
  language: string,
  user: UserSuggestionProfile,
  swapGenres: Set<string>,
  clubGenres: Set<string>,
): number {
  let score = 0;
  const fav = new Set(user.favoriteGenres.map((g) => g.toLowerCase()));
  const genreLower = genre.toLowerCase();

  if (fav.has(genreLower)) score += 15;
  if (swapGenres.has(genre)) score += 8;
  if (clubGenres.has(genre)) score += 5;

  const userLangs = new Set(user.languages.map((l) => l.toLowerCase()));
  if (userLangs.has(language.toLowerCase())) score += 3;

  return score;
}
