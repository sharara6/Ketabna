# Ketabna Cloud Functions

## Functions

| Name                       | Trigger                                | Purpose                                                             |
| -------------------------- | -------------------------------------- | ------------------------------------------------------------------- |
| `sendDailyBookSuggestions` | Every day **6:00 PM** (`Africa/Cairo`) | `book_suggestion` + `club_suggestion` (separate 24h cooldowns each) |
| `sendPushOnNotification`   | `notifications/{id}` onCreate          | Send FCM push using the user's `fcmToken`                           |

## Matching logic (`bookSuggestions.ts`)

For each user with **city** + **favorite genres**:

1. Skip if a suggestion was sent in the last **24 hours**
2. Load interest signals:
   - `favoriteGenres`
   - Genres from **completed/accepted** swaps
   - Genres from **book clubs** they joined
3. Query available books in the same **city** (up to 80, newest first)
4. Score books (genre, neighborhood, language, recency) — minimum score **18**
5. Create notification + update `lastBookSuggestionAt` / `lastBookSuggestionBookId` on the user doc

Tap opens **book detail** via `data.bookId` → `AppRoutes.bookDetail(bookId)`.

## Club matching (`clubSuggestions.ts`)

For users who are **in at least one club** with **favorite genres** set:

1. Load clubs they joined → build **club name** / **bookTitle** lists
2. Query **public** clubs they have not joined (up to 80, by `lastActivityAt`)
3. **Gate:** candidate must match a joined club’s **name** or **bookTitle** (same title-matching rules as books use for neighborhood)
4. If matched, score with the **same genre algorithm** as books (+ title-match bonus, language, recency)
5. Min score **18** → `club_suggestion` notification with `data: { clubId }` only

Tap opens **club detail** via `AppRoutes.clubDetail(clubId)`.

## Test notifications

See **[TESTING.md](./TESTING.md)** for per-type test functions (`testNotifSwapRequest`, `testNotifNewMessage`, …) and curl examples.

## Deploy

```bash
cd functions
npm install
npm run build
cd ..
firebase deploy --only functions
```

First deploy may prompt you to enable Cloud Scheduler and billing (scheduled functions).

## Test locally

```bash
cd functions && npm run build
firebase emulators:start --only functions,firestore
```

## User fields (written by the function)

- `lastBookSuggestionAt` — `Timestamp`
- `lastBookSuggestionBookId` — `string` (avoids repeating the same book)
