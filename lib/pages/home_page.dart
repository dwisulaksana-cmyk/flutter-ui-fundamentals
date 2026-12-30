// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final email = AuthService.instance.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('KosFinder')),
      body: Center(child: Text('Login sebagai: $email')),
    );
  }
}
