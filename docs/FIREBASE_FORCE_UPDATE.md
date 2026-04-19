# Firebase Force Update

The app uses Firebase Remote Config to enforce a minimum app version. If the installed version is below the required minimum, the user is shown a full-screen “Update required” page and must open the store to update.

## Setup (one-time)

1. **Firebase project**
   - Create or use a project at [Firebase Console](https://console.firebase.google.com).
   - Add an **Android** app with package name `com.iwasthere.app`.
   - Add an **iOS** app with your bundle ID (if you build for iOS).
   - Enable **Remote Config** in the console.

2. **Config files**
   - **Android:** Download `google-services.json` from the Firebase project and place it in `android/app/`.
   - **iOS:** Download `GoogleService-Info.plist` and add it to the `ios/Runner` target in Xcode.

3. **Remote Config parameters**
   In Firebase Console → Remote Config, add (String) parameters:
   - `requiredMinimumVersion` — e.g. `1.0.0`. Users with a lower app version see the force-update screen.
   - (Optional) `recommendedMinimumVersion` — e.g. `1.0.0`. Reserved for a future skippable “update available” dialog.
   - (Optional) `androidStoreUrl` / `iosStoreUrl` — full store URLs. If omitted, the app uses `market://details?id=com.iwasthere.app` (Android) and `https://apps.apple.com/app/id<APP_ID>` (iOS); replace the iOS App ID in code when the app is on the App Store.

## Releasing a new version

When you release a new build that must be required:

1. Publish the new version to the store (internal/closed/open as needed).
2. In Firebase Console → Remote Config, set `requiredMinimumVersion` to the new version (e.g. `1.1.0`).
3. Publish the Remote Config changes.

Users on older versions will see the force-update screen on next app launch until they update.

## Testing

- Set `requiredMinimumVersion` in Remote Config to a value **higher** than your current app version (e.g. `99.0.0`), then launch the app to verify the force-update screen and the Update button opening the store.
- Set it back to your current version (e.g. `1.0.0`) for normal use.
