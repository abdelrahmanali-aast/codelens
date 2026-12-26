import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';
import 'firebase_options.dart';

/// Local testing only: `--dart-define=USE_EMULATOR=true` connects the app to
/// the Firebase Emulator Suite running on the computer (no real project needed).
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

/// 10.0.2.2 is how the Android emulator reaches the host computer.
const _emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

const _emulatorOptions = FirebaseOptions(
  apiKey: 'demo-api-key',
  appId: '1:1234567890:android:0123456789abcdef',
  messagingSenderId: '1234567890',
  projectId: 'demo-codelens',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final firebaseReady = await _initFirebase();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: CodeLensApp(firebaseReady: firebaseReady),
    ),
  );
}

Future<bool> _initFirebase() async {
  try {
    await Firebase.initializeApp(
      options: _useEmulator
          ? _emulatorOptions
          : DefaultFirebaseOptions.currentPlatform,
    );
    if (_useEmulator) {
      await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
      FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8080);
    }
    return true;
  } catch (error) {
    debugPrint('Firebase initialization failed: $error');
    return false;
  }
}
