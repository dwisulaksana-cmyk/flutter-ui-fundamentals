// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:flutter/material.dart';

import '../app_keys.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final email = AuthService.instance.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                await AuthService.instance.logout();
              } on Exception catch (error) {
                if (!context.mounted) return;
                messengerKey.currentState?.showSnackBar(
                  SnackBar(
                    content: Text('Logout gagal: $error'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil<void>(
                MaterialPageRoute<void>(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Center(child: Text('Login sebagai: $email')),
    );
  }
}
