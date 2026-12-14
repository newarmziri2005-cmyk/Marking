# Market App (Flutter + Firebase)

1. flutter create . --org com.yourname --project-name market_app   (ل ناڤ ڤی فۆلدەری)
2. dart pub global activate flutterfire_cli && flutterfire configure   (firebase_options.dart دروست دکەت)
3. Firebase Console: Authentication (Email/Password) + Firestore + Storage چالاک بکە
4. firestore.rules و storage.rules د ناڤ Console دا دانە
5. خودان: ل Authentication یوزەرەکی چێبکە، پاشی ل Firestore دۆکیومێنتەکێ بکە:
   users/<UID>  =>  { name: "ناڤێ تە", email: "...", role: "owner" }
6. Android: android/app/src/main/AndroidManifest.xml  <uses-permission android:name="android.permission.CAMERA"/>
   (minSdkVersion 21+)
   iOS: ios/Runner/Info.plist  NSCameraUsageDescription
7. flutter run

## ئایکۆن
بعد flutter pub get:  dart run flutter_launcher_icons
ناڤێ ئەپی: android/app/src/main/AndroidManifest.xml  <application android:label="مارکێت" ...>
iOS: Info.plist  CFBundleDisplayName
