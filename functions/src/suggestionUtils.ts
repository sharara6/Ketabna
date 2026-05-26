import { admin, db } from "./firebaseAdmin";

export const MIN_BOOK_MATCH_SCORE = 30;
export const MIN_CLUB_MATCH_SCORE = 25;
export const SUGGESTION_COOLDOWN_HOURS = 24;

/** Book suggestion weights (highest → lowest). */
export const BOOK_SCORE = {
  neighborhood: 50,
  city: 30,
  genre: 20,
  recency: 5,
} as const;

/** Club suggestion weights (highest → lowest). */
export const CLUB_SCORE = {
  bookTitleMatchesClubName: 50,
  genre: 30,
  swapPartnerMember: 25,
  titleMatchWithUserClubs: 15,
  recency: 5,
} as const;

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

export function normalizeText(value: string): string {
  return value.trim().toLowerCase().replace(/\s+/g, " ");
}

/**
 * Hard filter: item language (book or club) must fit the user's profile languages.
 */
export function profileLanguageMatchesUser(
  userLanguages: string[],
  bookLanguage: string,
): boolean {
  if (userLanguages.length === 0) return false;

  const langs = new Set(userLanguages.map((l) => normalizeText(l)));
  const book = normalizeText(bookLanguage);

  if (book === "both") {
    return langs.has("arabic") || langs.has("english");
  }
  if (book === "arabic") return langs.has("arabic");
  if (book === "english") return langs.has("english");
  if (langs.has("other languages")) {
    return book === "other" || book === "other languages" || book.length > 0;
  }
  return langs.has(book);
}

/** @deprecated Use profileLanguageMatchesUser */
export const bookLanguageMatchesUser = profileLanguageMatchesUser;

export function titlesMatch(a: string, b: string): boolean {
  const left = normalizeText(a);
  const right = normalizeText(b);
  if (!left || !right) return false;
  if (left === right) return true;
  if (left.length >= 4 && right.length >= 4) {
    return left.includes(right) || right.includes(left);
  }
  return false;
}

export async function loadSwapPartnerIds(userId: string): Promise<Set<string>> {
  const partners = new Set<string>();
  const statuses = ["completed", "accepted"];

  for (const field of ["requesterId", "ownerId"] as const) {
    const snap = await db
      .collection("swapRequests")
      .where(field, "==", userId)
      .limit(40)
      .get();

    for (const doc of snap.docs) {
      const data = doc.data();
      const status = data.status as string | undefined;
      if (!status || !statuses.includes(status)) continue;

      const requesterId = data.requesterId as string | undefined;
      const ownerId = data.ownerId as string | undefined;
      if (field === "requesterId" && ownerId) partners.add(ownerId);
      if (field === "ownerId" && requesterId) partners.add(requesterId);
    }
  }
  return partners;
}

/** Score a book: neighborhood (largest) → city → favorite genre. */
export function scoreBookCandidate(
  book: {
    ownerId: string;
    genre: string;
    language: string;
    city: string;
    neighborhood: string;
    createdAt: admin.firestore.Timestamp;
  },
  user: UserSuggestionProfile,
): number {
  if (book.ownerId === user.uid) return 0;
  if (!profileLanguageMatchesUser(user.languages, book.language)) return 0;

  let score = 0;

  const userCity = normalizeText(user.city ?? "");
  const bookCity = normalizeText(book.city);
  if (userCity && bookCity && userCity === bookCity) {
    score += BOOK_SCORE.city;
  }

  const userHood = normalizeText(user.neighborhood ?? "");
  const bookHood = normalizeText(book.neighborhood);
  if (userHood && bookHood && userHood === bookHood) {
    score += BOOK_SCORE.neighborhood;
  }

  const fav = new Set(user.favoriteGenres.map((g) => normalizeText(g)));
  if (book.genre && fav.has(normalizeText(book.genre))) {
    score += BOOK_SCORE.genre;
  }

  const ageDays =
    (Date.now() - book.createdAt.toDate().getTime()) / (1000 * 60 * 60 * 24);
  if (ageDays <= 7) score += BOOK_SCORE.recency;

  return score;
}
