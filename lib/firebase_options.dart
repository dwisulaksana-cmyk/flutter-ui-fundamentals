// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC8CtqOUvmIMSexrNutx90QW0GLjc8ILMU',
    appId: '1:68787931538:web:36c90b396a12c27804194b',
    messagingSenderId: '68787931538',
    projectId: 'kosfinder-ef844',
    authDomain: 'kosfinder-ef844.firebaseapp.com',
    storageBucket: 'kosfinder-ef844.firebasestorage.app',
  );
}
