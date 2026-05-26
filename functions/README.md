# Ketabna Cloud Functions

## Functions

| Name                       | Trigger                                | Purpose                                                             |
| -------------------------- | -------------------------------------- | ------------------------------------------------------------------- |
| `sendDailyBookSuggestions` | Every day **6:00 PM** (`Africa/Cairo`) | `book_suggestion` + `club_suggestion` (separate 24h cooldowns each) |
| `sendPushOnNotification`   | `notifications/{id}` onCreate          | Send FCM push using the user's `fcmToken`                           |

## Book matching (`bookSuggestions.ts` + `suggestionUtils.ts`)

For each user with **city** and at least one **language** on their profile (same language rules as books):

1. Skip if a book suggestion was sent in the last **24 hours**
2. Query available books in the same **city** (up to 80, newest first)
3. **Hard filter:** book `language` must match the user’s `languages` (Arabic / English / Both / Other)
4. **Score** (highest weight first):
   - Same **neighborhood** — 50
   - Same **city** — 30
   - **Favorite genre** match — 20
   - Listed in the last 7 days — 5
5. Minimum score **30** → `book_suggestion` with `data: { bookId }`

Tap opens **book detail** via `AppRoutes.bookDetail(bookId)`.

## Club matching (`clubSuggestions.ts`)

For users with at least one **language** on their profile:

1. Skip if a club suggestion was sent in the last **24 hours**
2. Load **swap partner** user IDs (completed/accepted swaps) and clubs the user already joined (for secondary title overlap)
3. Query **public** clubs the user has not joined (up to 80, by `lastActivityAt`)
4. **Hard filter:** club `language` must match the user’s `languages` (Arabic / English / Both)
5. **Score** (highest weight first):
   - Club **book title** matches club **name** — 50
   - **Favorite genre** matches club genre — 30
   - A **member** is someone the user swapped with before — 25
   - Title overlap with clubs the user already joined — 15
   - Active in the last 7 days — 5
6. Minimum score **25** → `club_suggestion` with `data: { clubId }`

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
