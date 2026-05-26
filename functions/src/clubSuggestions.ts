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

interface UserClubTitles {
  clubs: Array<{ name: string; bookTitle?: string }>;
}

interface ClubCandidate {
  id: string;
  name: string;
  bookTitle?: string;
  genre: string;
  language: string;
  memberIds: string[];
  lastActivityAt: admin.firestore.Timestamp;
  score: number;
  titleMatchKind: "name" | "bookTitle" | "both" | "none";
}

interface ClubSuggestionUser extends UserSuggestionProfile {
  lastClubSuggestionAt?: admin.firestore.Timestamp;
  lastClubSuggestionClubId?: string;
}

function normalizeTitle(value: string): string {
  return value.trim().toLowerCase().replace(/\s+/g, " ");
}

/** Club name ↔ club name, or bookTitle ↔ bookTitle (same rules for both). */
export function clubTitlesMatch(a: string, b: string): boolean {
  const left = normalizeTitle(a);
  const right = normalizeTitle(b);
  if (!left || !right) return false;
  if (left === right) return true;
  if (left.length >= 4 && right.length >= 4) {
    return left.includes(right) || right.includes(left);
  }
  return false;
}

export function getClubTitleMatch(
  candidate: { name: string; bookTitle?: string },
  userClubs: UserClubTitles,
): { matched: boolean; kind: ClubCandidate["titleMatchKind"] } {
  let nameMatch = false;
  let bookTitleMatch = false;

  for (const userClub of userClubs.clubs) {
    if (clubTitlesMatch(candidate.name, userClub.name)) {
      nameMatch = true;
    }
    const cBook = candidate.bookTitle ?? "";
    const uBook = userClub.bookTitle ?? "";
    if (cBook && uBook && clubTitlesMatch(cBook, uBook)) {
      bookTitleMatch = true;
    }
  }

  if (nameMatch && bookTitleMatch) {
    return { matched: true, kind: "both" };
  }
  if (nameMatch) return { matched: true, kind: "name" };
  if (bookTitleMatch) return { matched: true, kind: "bookTitle" };
  return { matched: false, kind: "none" };
}

async function loadUserClubTitles(userId: string): Promise<UserClubTitles> {
  const snap = await db
    .collection("bookClubs")
    .where("memberIds", "array-contains", userId)
    .limit(20)
    .get();

  const clubs = snap.docs.map((doc) => {
    const data = doc.data();
    return {
      name: (data.name as string) ?? "",
      bookTitle: data.bookTitle as string | undefined,
    };
  });

  return { clubs };
}

function scoreClub(
  club: Omit<ClubCandidate, "score" | "titleMatchKind"> & {
    titleMatchKind: ClubCandidate["titleMatchKind"];
  },
  user: ClubSuggestionUser,
  swapGenres: Set<string>,
  clubGenres: Set<string>,
  userHasJoinedClubs: boolean,
): number {
  if (club.memberIds.includes(user.uid)) return 0;

  // Gate: if user is in clubs, only suggest when a club title matches theirs.
  if (userHasJoinedClubs && club.titleMatchKind === "none") return 0;

  let score = scoreGenreAndLanguage(
    club.genre,
    club.language,
    user,
    swapGenres,
    clubGenres,
  );

  if (club.titleMatchKind === "name" || club.titleMatchKind === "both") {
    score += 20;
  }
  if (club.titleMatchKind === "bookTitle" || club.titleMatchKind === "both") {
    score += 15;
  }

  const ageDays =
    (Date.now() - club.lastActivityAt.toDate().getTime()) /
    (1000 * 60 * 60 * 24);
  if (ageDays <= 7) score += 5;

  return score;
}

async function findBestClub(
  user: ClubSuggestionUser,
  swapGenres: Set<string>,
  clubGenres: Set<string>,
  userClubTitles: UserClubTitles,
): Promise<ClubCandidate | null> {
  const userHasJoinedClubs = userClubTitles.clubs.length > 0;

  const clubsSnap = await db
    .collection("bookClubs")
    .where("isPrivate", "==", false)
    .orderBy("lastActivityAt", "desc")
    .limit(80)
    .get();

  let best: ClubCandidate | null = null;

  for (const doc of clubsSnap.docs) {
    const data = doc.data();
    const memberIds = (data.memberIds as string[]) ?? [];
    if (memberIds.includes(user.uid)) continue;

    const name = (data.name as string) ?? "Book club";
    const bookTitle = data.bookTitle as string | undefined;
    const titleMatch = getClubTitleMatch({ name, bookTitle }, userClubTitles);

    const candidateBase = {
      id: doc.id,
      name,
      bookTitle,
      genre: (data.genre as string) ?? "",
      language: (data.language as string) ?? "English",
      memberIds,
      lastActivityAt: data.lastActivityAt as admin.firestore.Timestamp,
      titleMatchKind: titleMatch.kind,
    };

    if (user.lastClubSuggestionClubId === candidateBase.id) continue;

    const score = scoreClub(
      candidateBase,
      user,
      swapGenres,
      clubGenres,
      userHasJoinedClubs,
    );
    if (score < MIN_MATCH_SCORE) continue;

    const candidate: ClubCandidate = { ...candidateBase, score };
    if (!best || score > best.score) {
      best = candidate;
    } else if (score === best.score) {
      if (candidate.lastActivityAt.toMillis() > best.lastActivityAt.toMillis()) {
        best = candidate;
      }
    }
  }

  return best;
}

async function createClubSuggestionNotification(
  user: ClubSuggestionUser,
  club: ClubCandidate,
): Promise<void> {
  const title = "📖 Book club for you!";
  const body = `"${club.name}" matches clubs you enjoy — tap to explore`;

  const notifRef = db.collection("notifications").doc();
  const now = admin.firestore.Timestamp.now();

  await notifRef.set({
    id: notifRef.id,
    userId: user.uid,
    type: "club_suggestion",
    title,
    body,
    data: { clubId: club.id },
    isRead: false,
    createdAt: now,
    senderName: "Ketabna",
  });

  await db.collection("users").doc(user.uid).update({
    lastClubSuggestionAt: now,
    lastClubSuggestionClubId: club.id,
  });
}

export async function processUserClubSuggestion(
  userId: string,
  userData: admin.firestore.DocumentData,
): Promise<"sent" | "skipped" | "no_match"> {
  const user: ClubSuggestionUser = {
    uid: userId,
    city: userData.city as string | undefined,
    neighborhood: userData.neighborhood as string | undefined,
    favoriteGenres: (userData.favoriteGenres as string[]) ?? [],
    languages: (userData.languages as string[]) ?? [],
    lastClubSuggestionAt: userData.lastClubSuggestionAt as
      | admin.firestore.Timestamp
      | undefined,
    lastClubSuggestionClubId: userData.lastClubSuggestionClubId as
      | string
      | undefined,
  };

  if (user.favoriteGenres.length === 0) return "skipped";

  if (hoursSince(user.lastClubSuggestionAt) < SUGGESTION_COOLDOWN_HOURS) {
    return "skipped";
  }

  const [swapGenres, clubGenres, userClubTitles] = await Promise.all([
    loadSwapGenres(userId),
    loadClubGenres(userId),
    loadUserClubTitles(userId),
  ]);

  // Need at least one joined club so we can match club title ↔ club title.
  if (userClubTitles.clubs.length === 0) return "skipped";

  const best = await findBestClub(user, swapGenres, clubGenres, userClubTitles);
  if (!best) return "no_match";

  await createClubSuggestionNotification(user, best);
  return "sent";
}

export async function runDailyClubSuggestions(): Promise<{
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
        const result = await processUserClubSuggestion(doc.id, doc.data());
        if (result === "sent") stats.sent++;
        else if (result === "skipped") stats.skipped++;
        else stats.noMatch++;
      } catch (err) {
        stats.errors++;
        console.error(`Club suggestion failed for ${doc.id}:`, err);
      }
    }

    lastDoc = page.docs[page.docs.length - 1];
    if (page.size < pageSize) break;
  }

  return stats;
}
