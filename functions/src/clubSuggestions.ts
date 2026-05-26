import * as admin from "firebase-admin";
import { db } from "./firebaseAdmin";
import {
  CLUB_SCORE,
  hoursSince,
  loadSwapPartnerIds,
  MIN_CLUB_MATCH_SCORE,
  normalizeText,
  profileLanguageMatchesUser,
  SUGGESTION_COOLDOWN_HOURS,
  titlesMatch,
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
}

interface ClubSuggestionUser extends UserSuggestionProfile {
  lastClubSuggestionAt?: admin.firestore.Timestamp;
  lastClubSuggestionClubId?: string;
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

/** True when the club's book title aligns with the club name (primary club signal). */
function bookTitleMatchesClubName(
  name: string,
  bookTitle?: string,
): boolean {
  if (!bookTitle?.trim()) return false;
  return titlesMatch(bookTitle, name);
}

/** Secondary title overlap with clubs the user already joined. */
function titleMatchesUserClubs(
  candidate: { name: string; bookTitle?: string },
  userClubs: UserClubTitles,
): boolean {
  for (const userClub of userClubs.clubs) {
    if (titlesMatch(candidate.name, userClub.name)) return true;
    const cBook = candidate.bookTitle ?? "";
    const uBook = userClub.bookTitle ?? "";
    if (cBook && titlesMatch(cBook, userClub.name)) return true;
    if (cBook && uBook && titlesMatch(cBook, uBook)) return true;
  }
  return false;
}

function scoreClub(
  club: Omit<ClubCandidate, "score">,
  user: ClubSuggestionUser,
  swapPartnerIds: Set<string>,
  userClubTitles: UserClubTitles,
): number {
  if (club.memberIds.includes(user.uid)) return 0;
  if (!profileLanguageMatchesUser(user.languages, club.language)) return 0;

  let score = 0;

  if (bookTitleMatchesClubName(club.name, club.bookTitle)) {
    score += CLUB_SCORE.bookTitleMatchesClubName;
  }

  const fav = new Set(user.favoriteGenres.map((g) => normalizeText(g)));
  if (club.genre && fav.has(normalizeText(club.genre))) {
    score += CLUB_SCORE.genre;
  }

  const hasSwapPartnerMember = club.memberIds.some((id) =>
    swapPartnerIds.has(id),
  );
  if (hasSwapPartnerMember) {
    score += CLUB_SCORE.swapPartnerMember;
  }

  if (userClubTitles.clubs.length > 0 && titleMatchesUserClubs(club, userClubTitles)) {
    score += CLUB_SCORE.titleMatchWithUserClubs;
  }

  const ageDays =
    (Date.now() - club.lastActivityAt.toDate().getTime()) /
    (1000 * 60 * 60 * 24);
  if (ageDays <= 7) score += CLUB_SCORE.recency;

  return score;
}

async function findBestClub(
  user: ClubSuggestionUser,
  swapPartnerIds: Set<string>,
  userClubTitles: UserClubTitles,
): Promise<ClubCandidate | null> {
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

    const candidateBase: Omit<ClubCandidate, "score"> = {
      id: doc.id,
      name: (data.name as string) ?? "Book club",
      bookTitle: data.bookTitle as string | undefined,
      genre: (data.genre as string) ?? "",
      language: (data.language as string) ?? "English",
      memberIds,
      lastActivityAt: data.lastActivityAt as admin.firestore.Timestamp,
    };

    if (user.lastClubSuggestionClubId === candidateBase.id) continue;

    const score = scoreClub(
      candidateBase,
      user,
      swapPartnerIds,
      userClubTitles,
    );
    if (score < MIN_CLUB_MATCH_SCORE) continue;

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

  if (user.languages.length === 0) return "skipped";

  if (hoursSince(user.lastClubSuggestionAt) < SUGGESTION_COOLDOWN_HOURS) {
    return "skipped";
  }

  const [swapPartnerIds, userClubTitles] = await Promise.all([
    loadSwapPartnerIds(userId),
    loadUserClubTitles(userId),
  ]);

  const best = await findBestClub(user, swapPartnerIds, userClubTitles);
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

// Re-export for tests
export { bookTitleMatchesClubName, titlesMatch };
