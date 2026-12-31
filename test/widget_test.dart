// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_ui_fundamentals/app_keys.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/pages/login_page.dart';
import 'package:flutter_ui_fundamentals/pages/kos_list_page.dart';
import 'package:flutter_ui_fundamentals/pages/register_page.dart';
import 'package:flutter_ui_fundamentals/widgets/role_guard.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/shared_preferences'),
          (methodCall) async {
            if (methodCall.method == 'getAll') return <String, Object>{};
            return null;
          },
        );

    await Supabase.initialize(
      url: 'https://test.supabase.co',
      anonKey: 'test-anon-key',
    );
  });

  testWidgets('KosFinder opens at login and links to registration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp());

    expect(navigatorKey.currentState, isNotNull);
    expect(messengerKey.currentState, isNotNull);
    expect(find.text('Login KosFinder'), findsOneWidget);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);

    await tester.tap(find.text('Belum punya akun? Register'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('Register KosFinder'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
    expect(find.text('Konfirmasi password wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Made Dwi');
    await tester.enterText(find.byType(TextFormField).at(1), 'invalid-email');
    await tester.enterText(find.byType(TextFormField).at(2), '12345');
    await tester.enterText(find.byType(TextFormField).at(3), 'not-matching');
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Email harus mengandung @'), findsOneWidget);
    expect(find.text('Password minimal 6 karakter'), findsOneWidget);
    expect(find.text('Konfirmasi password tidak sama'), findsOneWidget);
  });

  testWidgets('RoleGuard only shows content for an allowed role', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            RoleGuard(
              role: 'seeker',
              allowed: ['owner', 'admin'],
              child: Text('Owner tools'),
            ),
            RoleGuard(
              role: 'admin',
              allowed: ['admin'],
              child: Text('Admin tools'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Owner tools'), findsNothing);
    expect(find.text('Admin tools'), findsOneWidget);
  });

  testWidgets('Kos dialog releases its controllers after saving', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: KosListPage(role: 'owner')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Kos'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Kos Test');
    await tester.enterText(find.byType(TextFormField).at(1), 'Alamat Test');
    await tester.enterText(find.byType(TextFormField).at(2), '1000000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });
}
