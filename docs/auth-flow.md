# Pocket Wallet: Auth Flow (Sprint 2)

Phone number, OTP and PIN creation, with every error state.
Covers Story 2 (Log in with a code) and Story 3 (Create a PIN) in [user-stories.md](user-stories.md).

## Flow

```mermaid
flowchart TD
  open([App opens]) --> status{Auth status?}
  status -- authenticated --> home([Home])
  status -- unauthenticated --> phone[Phone screen]

  phone --> phoneValid{Valid Egyptian mobile number?}
  phoneValid -- no --> phoneErr[/"Error: enter a valid phone number"/] --> phone
  phoneValid -- yes --> sendCode[Send code]
  sendCode -- network error --> sendErr[/"Error: no connection, try again"/] --> phone
  sendCode -- number locked --> lockedOut[/"Error: too many tries, try again in 2 hours"/] --> phone
  sendCode -- ok --> otp["OTP screen: 2:00 countdown"]

  otp -- "Change number" --> phone
  otp --> verify{Check code}
  verify -- network error --> verifyErr[/"Error: no connection, try again"/] --> otp
  verify -- wrong, under 5 tries --> wrong[/"Error: incorrect code"/] --> otp
  verify -- 5th wrong try --> locked[/"Error: too many tries, request a new code"/] --> resend
  verify -- older than 2 min --> expired[/"Error: code expired, request a new code"/] --> resend
  otp -- "Resend, after 60s" --> resend{Resends left?}
  resend -- yes --> sendCode
  resend -- "no, 3 used" --> lockNumber[Lock this number for 2 hours] --> lockedOut

  verify -- correct --> hasPin{Has a PIN?}
  hasPin -- yes --> home
  hasPin -- no --> createPin[Create PIN: enter 6 digits]
  createPin --> weak{Easy to guess?}
  weak -- yes --> weakErr[/"Error: choose a harder PIN"/] --> createPin
  weak -- no --> confirmPin[Confirm PIN: enter again]
  confirmPin --> match{Same PIN?}
  match -- no --> mismatch[/"Error: PINs don't match"/] --> confirmPin
  match -- yes --> savePin[Save PIN] --> home
```

Parallelograms are error states. Each one shows a message and returns the user to a screen where they can act.

## Rules

| Rule | Value | Source |
| --- | --- | --- |
| Phone number | Egyptian mobile: `+20` then `10`, `11`, `12` or `15`, then 8 digits | New, see decision 4 |
| OTP length | 6 digits | Story 2 |
| OTP valid for | 2 minutes | Story 2 |
| Resend | Enabled after 60 seconds, max 3 times | Story 2 |
| Wrong tries | 5 per code, then a new code is needed | Story 2 |
| Lockout | 2 hours, when the last code fails or expires and no resends are left | New, see decision 6 |
| PIN length | 6 digits | Story 3 |
| Easy PIN | All the same digit (`111111`), ascending (`123456`) or descending (`654321`) | Assumptions |

## Auth status

The router decides where the user may go from one value: the auth status.

| Status | Meaning | Allowed routes |
| --- | --- | --- |
| `unauthenticated` | No session, or the app was killed before a PIN was saved | `/login`, `/login/otp` |
| `pinRequired` | OTP verified, no PIN yet | `/create-pin` |
| `authenticated` | OTP verified and a PIN exists | `/home` and the rest of the app |

Redirect rule: if the requested route is not allowed for the current status, go to the first allowed route of that status.
Examples: an `unauthenticated` user opening `/home` lands on `/login`; an `authenticated` user going back to `/login` lands on `/home`.

## Decisions

1. **Three statuses, not a logged-in boolean.**
   A boolean can't express "OTP done, PIN missing". With a third status the router keeps the user on PIN creation, so they can't skip it.

2. **`pinRequired` is kept in memory only.**
   Story 3 says killing the app during PIN creation sends the user back to Login. Not saving that status gives this for free.

3. **Create and confirm PIN are two steps of one screen (`/create-pin`).**
   On a mismatch, only the confirmation is entered again. A deep link straight to "confirm" makes no sense, so it doesn't need its own route.

4. **Phone validation runs in the app before any request.**
   The user gets feedback instantly, and a request is never sent for a number that can't work. The server will validate again (Sprint 3).

5. **A returning user with a PIN goes straight to Home after the OTP.**
   As in Story 2. Unlocking the app with the PIN on later launches belongs to the secure storage work (Sprint 7).

6. **Running out of codes locks the phone number for 2 hours.**
   1 code plus 3 resends gives 4 codes, up to 20 guesses. After that, the number is locked.
   The lock belongs to the number, not the screen: going back and entering the same number again still shows the lockout.
   Without it, "start again" would give unlimited codes and unlimited guesses.

## Mock behavior (Sprint 2)

There is no API yet, so a fake repository stands in for it:

- Any valid number gets a code. The correct code is always `123456`.
- `+201000000000` simulates a network error when sending the code, to show that error state.
- No user has a PIN yet, so every login continues to PIN creation.
- The lockout is kept in memory, so restarting the app clears it. The real lock is enforced by the server (Sprint 3).
