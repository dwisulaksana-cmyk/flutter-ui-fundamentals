// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  AuthService._() : _client = Supabase.instance.client;

  static final AuthService instance = AuthService._();

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  bool get isLoggedIn => currentUser != null;

  Future<AuthResponse> register(
    String email,
    String password, {
    String name = '',
    String role = 'seeker',
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'name': name, 'role': role},
    );
  }

  Future<AuthResponse> login(String email, String password) {
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() {
    return _client.auth.signOut();
  }
}
