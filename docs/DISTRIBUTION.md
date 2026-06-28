# Distribution: signing & notarization

> ⚠️ **Gated on a paid Apple Developer account.** Everything here requires the
> Apple Developer Program ($99/yr) and a **Developer ID Application** certificate.
> Until then, FocusTime ships ad-hoc signed (see "Running an unsigned build" below).
> The model and CI are already prepared so this is a drop-in when you're ready.

## Why notarize?

Without notarization, Gatekeeper blocks the app on other Macs ("can't be opened
because Apple cannot check it for malicious software"). Notarization is Apple's
automated security scan that clears that warning for distribution outside the App Store.

## One-time setup (with a Developer account)

1. In Xcode → Settings → Accounts, add your Apple ID and let it create a
   **Developer ID Application** certificate (or create one at developer.apple.com).
2. Export the certificate + private key as a `.p12` (Keychain Access → export).
3. Create an **app-specific password** for notarization at appleid.apple.com.
4. Note your **Team ID** (developer.apple.com → Membership).

## Local notarized build

```bash
# 1. Build Release (hardened runtime is already enabled in project.yml)
xcodegen generate
xcodebuild -scheme FocusTime -configuration Release -derivedDataPath build \
  -destination 'platform=macOS' build
APP="build/Build/Products/Release/FocusTime.app"

# 2. Re-sign with your Developer ID (replaces the ad-hoc signature)
codesign --force --deep --options runtime --timestamp \
  --sign "Developer ID Application: YOUR NAME (TEAMID)" "$APP"

# 3. Zip and notarize
ditto -c -k --sequesterRsrc --keepParent "$APP" FocusTime.zip
xcrun notarytool submit FocusTime.zip \
  --apple-id "you@example.com" --team-id "TEAMID" --password "app-specific-pw" --wait

# 4. Staple the ticket so it works offline
xcrun stapler staple "$APP"
ditto -c -k --sequesterRsrc --keepParent "$APP" FocusTime.zip   # re-zip stapled app
```

## CI notarized build

`.github/workflows/notarize.yml` automates the above. It is **manual-dispatch only**
and needs these repository secrets (Settings → Secrets and variables → Actions):

| Secret | What it is |
|---|---|
| `APPLE_CERTIFICATE_P12` | base64 of your `.p12` (`base64 -i cert.p12 \| pbcopy`) |
| `APPLE_CERTIFICATE_PASSWORD` | password you set when exporting the `.p12` |
| `APPLE_SIGNING_IDENTITY` | e.g. `Developer ID Application: Your Name (TEAMID)` |
| `APPLE_ID` | your Apple ID email |
| `APPLE_TEAM_ID` | your 10-char Team ID |
| `APPLE_APP_PASSWORD` | the app-specific password |

Once the secrets exist, run the workflow from the Actions tab; it produces a
notarized, stapled `FocusTime.zip` artifact.

## Running an unsigned (ad-hoc) build today

The releases on GitHub are ad-hoc signed, so first launch needs one of:

- **Right-click → Open** (then confirm), or
- `xattr -dr com.apple.quarantine /path/to/FocusTime.app`
