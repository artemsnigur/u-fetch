import 'package:firebase_core/firebase_core.dart';

/// The Firebase project of this build, from the FIREBASE_* values in env.json (see config.dart).
/// They are in the Firebase console under Project settings, in the Android app.
const firebaseOptions = FirebaseOptions(
  apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
  appId: String.fromEnvironment('FIREBASE_APP_ID'),
  messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
  projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
);

/// Without a project, favourites and categories are kept in memory until the app is closed.
bool get hasFirebase => firebaseOptions.projectId.isNotEmpty && firebaseOptions.apiKey.isNotEmpty;
