# Android / iOS platform setup

Since this ZIP contains only `lib/` + `pubspec.yaml` (the Dart/Flutter source,
not a full generated platform scaffold), after running `flutter create .` in
this folder (see README) add the following:

## android/app/src/main/AndroidManifest.xml
Add inside `<manifest>`, before `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
```

## ios/Runner/Info.plist
Add:

```xml
<key>NSCameraUsageDescription</key>
<string>Used to capture receipt photos for AI scanning.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Used to select receipt photos from your gallery.</string>
```
