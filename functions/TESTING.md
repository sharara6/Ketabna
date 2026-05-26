# Notification testing functions

Use these to verify **in-app notifications**, **FCM push**, and **tap navigation** for every type.

| Type            | HTTP function name        | `type` value      |
| --------------- | ------------------------- | ----------------- |
| Swap request    | `testNotifSwapRequest`    | `swap_request`    |
| Swap accepted   | `testNotifSwapAccepted`   | `swap_accepted`   |
| Swap declined   | `testNotifSwapDeclined`   | `swap_declined`   |
| Swap completed  | `testNotifSwapCompleted`  | `swap_completed`  |
| New message     | `testNotifNewMessage`     | `new_message`     |
| New discussion  | `testNotifNewDiscussion`  | `new_discussion`  |
| New reply       | `testNotifNewReply`       | `new_reply`       |
| Book suggestion | `testNotifBookSuggestion` | `book_suggestion` |
| Club suggestion | `testNotifClubSuggestion` | `club_suggestion` |

There is also:

- **`testNotification`** — callable (from app / Firebase SDK, must be signed in)
- **`testNotificationsHttp`** — one HTTP endpoint, pass `type` in the body/query

---

## 1. Deploy (once)

```bash
cd functions
npm install
npm run build
cd ..
firebase deploy --only functions
```

Set a secret for HTTP testing (production). Example value `test`:

```bash
firebase functions:secrets:set NOTIFICATION_TEST_SECRET
# When prompted, enter your secret (e.g. test)
```

**Important:** HTTP test functions bind this secret at deploy time (`secrets: ["NOTIFICATION_TEST_SECRET"]` in code). You must **redeploy after setting the secret**:

```bash
cd functions && npm run build && cd ..
firebase deploy --only functions
```

**Emulator:** default secret is `local-test-secret` (no setup needed).

---

## 2. Run with HTTP (easiest — curl or browser)

Replace:

- `YOUR_USER_ID` — Firebase Auth uid of the account that should receive the notification (must be logged in on the device)
- `YOUR_SECRET` — value of `NOTIFICATION_TEST_SECRET`, or `local-test-secret` in emulator
- `REGION` — e.g. `us-central1` (check Firebase Console → Functions)
- `PROJECT` — `ketabna-53a81`

### Emulator

Start emulators (from repo root):

```bash
cd functions && npm run build && cd ..
firebase emulators:start --only functions,firestore
```

Example — swap request:

```bash
curl "http://127.0.0.1:5001/ketabna-53a81/us-central1/testNotifSwapRequest?secret=local-test-secret&userId=YOUR_USER_ID"
```

### Production (PowerShell)

```powershell
$SECRET = "test"   # must match NOTIFICATION_TEST_SECRET in Firebase
$UID = "YOUR_FIREBASE_AUTH_UID"
$BASE = "https://us-central1-ketabna-53a81.cloudfunctions.net"

Invoke-WebRequest "$BASE/testNotifNewMessage?secret=$SECRET&userId=$UID"
```

### Production (curl)

```bash
curl "https://us-central1-ketabna-53a81.cloudfunctions.net/testNotifSwapRequest?secret=YOUR_SECRET&userId=YOUR_USER_ID"
```

### All types (same pattern)

```bash
BASE="https://us-central1-ketabna-53a81.cloudfunctions.net"
SECRET="YOUR_SECRET"
UID="YOUR_USER_ID"

curl "$BASE/testNotifSwapRequest?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifSwapAccepted?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifSwapDeclined?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifSwapCompleted?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifNewMessage?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifNewDiscussion?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifNewReply?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifBookSuggestion?secret=$SECRET&userId=$UID"
curl "$BASE/testNotifClubSuggestion?secret=$SECRET&userId=$UID"
```

### Unified HTTP endpoint

```bash
curl -X POST "$BASE/testNotificationsHttp" \
  -H "Content-Type: application/json" \
  -d "{\"secret\":\"YOUR_SECRET\",\"userId\":\"YOUR_USER_ID\",\"type\":\"new_message\"}"
```

### Optional IDs (real navigation)

If omitted, the function tries to load **your** swap / chat / club / book from Firestore. You can override:

```bash
curl "$BASE/testNotifSwapRequest?secret=$SECRET&userId=$UID&requestId=REAL_SWAP_ID"
curl "$BASE/testNotifNewMessage?secret=$SECRET&userId=$UID&conversationId=REAL_CONV_ID"
curl "$BASE/testNotifNewDiscussion?secret=$SECRET&userId=$UID&clubId=REAL_CLUB_ID&discussionId=REAL_DISCUSSION_ID"
curl "$BASE/testNotifBookSuggestion?secret=$SECRET&userId=$UID&bookId=REAL_BOOK_ID&bookTitle=1984&neighborhood=Zamalek"
```

Response example:

```json
{
  "ok": true,
  "notificationId": "abc123",
  "type": "swap_request",
  "userId": "...",
  "title": "New swap request",
  "body": "...",
  "data": { "requestId": "..." },
  "resolvedIds": { "requestId": "...", "conversationId": "...", ... }
}
```

---

## 3. Run callable from Flutter (signed-in user)

```dart
import 'package:cloud_functions/cloud_functions.dart';

final functions = FirebaseFunctions.instanceFor(region: 'us-central1');

Future<void> testSwapRequestNotif() async {
  final result = await functions.httpsCallable('testNotification').call({
    'type': 'swap_request',
    // userId optional — defaults to current user
    // 'requestId': 'optional-real-id',
  });
  debugPrint(result.data);
}
```

`type` values: `swap_request`, `swap_accepted`, `swap_declined`, `swap_completed`, `new_message`, `new_discussion`, `new_reply`, `book_suggestion`.

You can only target **your own** `userId` when using the callable.

---

## 4. What to verify on device

1. **Push** — notification appears in the system tray (app in background).
2. **In-app list** — bell → Notifications screen shows the new row.
3. **Tap** — opens the correct screen:
   - Swap types → swap detail (or Requests)
   - Message → chat
   - Discussion / reply → discussion thread
   - Book suggestion → book detail
   - Club suggestion → club detail
4. **Foreground** — in-app toast when app is open.

---

## 5. Logs

```bash
firebase functions:log --only testNotifSwapRequest
firebase functions:log --only sendPushOnNotification
```

---

## Security note

HTTP test endpoints require `NOTIFICATION_TEST_SECRET`. Do not ship the secret in the app. Remove or restrict these functions before production if you do not need them.
