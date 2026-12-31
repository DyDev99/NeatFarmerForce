# Google sign in

The app uses `firebase_auth` with `google_sign_in`. The code is in `lib/features/account/data/firebase_google_accounts.dart`.

## The private files

`google-services.json` and `GoogleService-Info.plist` are not in git. Download them **after** you turn Google on and add the SHA-1. Files downloaded before that have no client id, and sign in will not work.

## Four steps

1. **Turn Google on.** Firebase console > Authentication > Sign-in method > Google > Enable > Save.
2. **Add your SHA-1.** On the computer that builds the app:

   ```bash
   cd android
   ./gradlew signingReport
   ```

   (The `gradlew` file appears after the first `flutter run` or `flutter build apk`.) Copy the SHA-1 of the `debug` variant to Firebase console > Project settings > Your apps > Android app > Add fingerprint.
3. **Download both files** from Project settings > Your apps.
4. **Put them in the project:**

   ```bash
   dart run tool/google_setup.dart path/to/google-services.json path/to/GoogleService-Info.plist
   ```

   The tool checks the files, copies them, and writes the address that brings an iPhone back from Google to `ios/Flutter/Google.xcconfig`, which is private too.

Then run on a real phone, or on an emulator with the Play Store.

## Before the Play Store

Add two more SHA-1 values to Firebase: the one of your upload key, and the one from Play Console > App integrity > App signing. Then download `google-services.json` again. Without them Google sign in works for you and fails for everyone who installs from the store.

## If it does not work

| What you see | Usual reason |
|---|---|
| "Google sign in is not set up yet" | Run `dart run tool/google_setup.dart` and read what is missing |
| You choose an account and nothing happens, on Android | Wrong or missing SHA-1. Android reports this as "canceled". Look for `Google sign in:` in the log |
| It works in debug and not in release | The SHA-1 of the release key is missing |

## The Google logo on the button

Google's branding rules ask for its "G" on this button. Download it from Google's sign in branding page, put it in `assets/images/`, and write its path in `GoogleButton.logo`.

## iPhone and the App Store

Apple asks apps that offer sign in with Google to also offer another way that protects privacy, such as Sign in with Apple. There are exceptions. Read App Review Guideline 4.8 before you send the app.

## Keep these files private

Git ignores them. Do not add them by force. Also limit each key to your app in the Google Cloud console, and write Firebase security rules before you store anything there.
