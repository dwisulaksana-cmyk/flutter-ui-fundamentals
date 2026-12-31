// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:flutter/material.dart';

import '../app_keys.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<UserProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = ProfileService().getMyProfile();
  }

  void _retryProfileLoad() {
    setState(() {
      _profileFuture = ProfileService().getMyProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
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
      body: FutureBuilder<UserProfile?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Gagal memuat profil: ${snapshot.error}'),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _retryProfileLoad,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data;
          if (profile == null) {
            return const Center(child: Text('Profil pengguna tidak ditemukan.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(title: const Text('Nama'), subtitle: Text(profile.name)),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Email'),
                      subtitle: Text(profile.email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Role'),
                      subtitle: Text(profile.role),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
