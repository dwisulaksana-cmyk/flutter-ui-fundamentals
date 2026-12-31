// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'dart:async';

import 'package:flutter/material.dart';

import '../app_keys.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/profile_service.dart';
import '../widgets/role_guard.dart';
import 'kos_list_page.dart';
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
    unawaited(NotificationService.instance.requestPermission());
  }

  void _retryProfileLoad() {
    setState(() {
      _profileFuture = ProfileService().getMyProfile();
    });
  }

  Future<void> _logout(BuildContext context) async {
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
  }

  AppBar _buildAppBar(BuildContext context, String title) {
    return AppBar(
      title: Text(title),
      actions: [
        IconButton(
          tooltip: 'Logout',
          icon: const Icon(Icons.logout),
          onPressed: () => _logout(context),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: _buildAppBar(context, 'KosFinder'),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: _buildAppBar(context, 'KosFinder'),
            body: Center(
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
            ),
          );
        }

        final profile = snapshot.data;
        if (profile == null) {
          return Scaffold(
            appBar: _buildAppBar(context, 'KosFinder'),
            body: const Center(child: Text('Profil pengguna tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: _buildAppBar(context, 'KosFinder (${profile.role})'),
          body: ListView(
            children: [
              ListTile(
                title: Text(
                  profile.name.isEmpty ? profile.email : profile.name,
                ),
                subtitle: Text('${profile.email} • ${profile.role}'),
              ),
              const Divider(),
              ListTile(
                title: const Text('Daftar Kos'),
                onTap: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => KosListPage(role: profile.role),
                    ),
                  );
                },
              ),
              RoleGuard(
                role: profile.role,
                allowed: const ['owner', 'admin'],
                child: const ListTile(title: Text('My Kos')),
              ),
              RoleGuard(
                role: profile.role,
                allowed: const ['admin'],
                child: const ListTile(title: Text('Kelola Data (Admin)')),
              ),
            ],
          ),
          floatingActionButton: RoleGuard(
            role: profile.role,
            allowed: const ['owner', 'admin'],
            child: FloatingActionButton.extended(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Form Tambah Kos belum tersedia.'),
                  ),
                );
              },
              icon: const Icon(Icons.add_home),
              label: const Text('Tambah Kos'),
            ),
          ),
        );
      },
    );
  }
}
