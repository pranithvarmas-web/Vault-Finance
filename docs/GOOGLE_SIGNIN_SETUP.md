# Google Sign-In Setup — Vault Android

## Status: WORKING (verified May 2026)

This doc captures exactly how Google Sign-In is configured so it can be reproduced for release builds or new team members.

---

## Architecture

```
Flutter app
  └── GoogleSignIn(serverClientId: WEB_CLIENT_ID)
        └── Android SDK reads google-services.json → finds Android OAuth client
        └── Requests ID token signed for WEB_CLIENT_ID
              └── Supabase.signInWithIdToken(provider: google, idToken)
                    └── Supabase verifies token using Web client ID + Secret
```

---

## Credentials

| Item | Value |
|---|---|
| Package name | `com.finance.vault` |
| Google Cloud project | `vault-497117` |
| Firebase project | `vault-497117` (same) |
| Android client ID | `117788972188-q5er5pqpmu8b8o3f4iprpbcnhdlba1c3.apps.googleusercontent.com` |
| Web client ID | `117788972188-og6sfntilr07mtfvo6pim570e0c9p0ja.apps.googleusercontent.com` |
| Debug SHA-1 | `58:F9:8B:37:F0:AC:13:0E:56:19:A1:7B:C8:D4:A2:54:0B:0F:27:75` |

---

## Files changed

- `android/app/google-services.json` — from Firebase Console (contains Android client)
- `android/settings.gradle.kts` — added `com.google.gms.google-services` plugin
- `android/app/build.gradle.kts` — applied `com.google.gms.google-services` plugin
- `.env` — `GOOGLE_WEB_CLIENT_ID` = Web client ID (NOT Android client ID)
- `lib/services/auth_service.dart` — `GoogleSignIn(serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID'])`

---

## Required setup in Google Cloud Console

1. **Android OAuth client** (type: Android)
   - Package name: `com.finance.vault`
   - SHA-1: debug keystore SHA-1

2. **Web OAuth client** (type: Web application)
   - No redirect URIs needed
   - Client ID → `.env` as `GOOGLE_WEB_CLIENT_ID`
   - Client Secret → Supabase Google provider settings

3. **OAuth Consent Screen**
   - External, Testing mode (add test emails) or Published
   - App name: Vault

4. **People API** — must be enabled

---

## Required setup in Supabase

Authentication → Providers → Google:
- Client ID = Web client ID
- Client Secret = Web client secret
- Enabled: ON

---

## Required setup in Firebase

1. Add Firebase to Google Cloud project `vault-497117`
2. Register Android app: package `com.finance.vault` + SHA-1
3. Download `google-services.json` → place at `android/app/google-services.json`

---

## For release build

The debug SHA-1 only works for debug APKs. For Play Store release:
1. Create release keystore: `keytool -genkey -v -keystore vault-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias vault`
2. Get release SHA-1: `keytool -list -v -keystore vault-release.jks`
3. Add release SHA-1 to the Android OAuth client in Google Cloud Console
4. Add release SHA-1 to Firebase Android app

---

## Common errors

| Error | Cause | Fix |
|---|---|---|
| `ApiException: 10` | Wrong SHA-1, wrong package name, using Android client ID as serverClientId, missing google-services.json | Verify all 4 setup items above |
| `ApiException: 12500` | OAuth consent screen not configured | Set up consent screen |
| `idToken is null` | serverClientId is null or wrong type | Verify GOOGLE_WEB_CLIENT_ID is the Web client, not Android |
