import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mon_sirh/main.dart';
import 'package:provider/provider.dart';
import 'package:mon_sirh/providers/auth_provider.dart';
import 'package:mon_sirh/providers/conge_provider.dart';
import 'package:mon_sirh/providers/employe_provider.dart';

Widget app() => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CongeProvider()),
        ChangeNotifierProvider(create: (_) => EmployeProvider()),
      ],
      child: const MonSirhApp(),
    );

void main() {
  for (final taille in const [Size(320, 640), Size(430, 900), Size(1100, 800)]) {
    testWidgets("l'écran de connexion s'affiche sans débordement à $taille",
        (tester) async {
      tester.view.physicalSize = taille;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Mon SIRH'), findsOneWidget);
      expect(find.text('Se connecter'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
