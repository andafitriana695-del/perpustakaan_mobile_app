import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mobile_app/providers/auth_provider.dart';
import 'package:mobile_app/providers/katalog_provider.dart';
import 'package:mobile_app/providers/permintaan_provider.dart';
import 'package:mobile_app/providers/riwayat_provider.dart';
import 'package:mobile_app/screens/beranda_screen.dart';
import 'package:mobile_app/screens/katalog_screen.dart';
import 'package:mobile_app/screens/menu_screen.dart';
import 'package:mobile_app/screens/profil_screen.dart';
import 'package:mobile_app/screens/register_screen.dart';
import 'package:mobile_app/screens/riwayat_screen.dart';

/// Smoke test layout di lebar layar HP (bukan lebar default test yang lebar),
/// supaya overflow/RenderFlex yang cuma muncul di layar sempit ikut ketangkap.
Future<List<FlutterErrorDetails>> _renderAtPhoneWidth(WidgetTester tester, Widget screen) async {
  final errors = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details);
    originalOnError?.call(details);
  };

  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => KatalogProvider()),
        ChangeNotifierProvider(create: (_) => RiwayatProvider()),
        ChangeNotifierProvider(create: (_) => PermintaanProvider()),
      ],
      child: MaterialApp(home: screen),
    ),
  );

  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));

  FlutterError.onError = originalOnError;

  if (errors.isNotEmpty) {
    // ignore: avoid_print
    print('=== ${errors.length} error(s) ===');
    for (final e in errors) {
      // ignore: avoid_print
      print(e.exceptionAsString());
    }
  }

  return errors;
}

void main() {
  testWidgets('KatalogScreen', (tester) async {
    expect(await _renderAtPhoneWidth(tester, const KatalogScreen()), isEmpty);
  });

  testWidgets('RiwayatScreen', (tester) async {
    expect(await _renderAtPhoneWidth(tester, const RiwayatScreen()), isEmpty);
  });

  testWidgets('BerandaScreen', (tester) async {
    expect(await _renderAtPhoneWidth(tester, const BerandaScreen()), isEmpty);
  });

  testWidgets('ProfilScreen', (tester) async {
    expect(await _renderAtPhoneWidth(tester, const ProfilScreen()), isEmpty);
  });

  testWidgets('MenuScreen', (tester) async {
    expect(await _renderAtPhoneWidth(tester, const MenuScreen()), isEmpty);
  });

  testWidgets('RegisterScreen', (tester) async {
    expect(await _renderAtPhoneWidth(tester, const RegisterScreen()), isEmpty);
  });
}
