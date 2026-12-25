import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/conge_provider.dart';
import 'firebase_options.dart';
import 'providers/employe_provider.dart';
import 'services/auth_backend.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final db = FirebaseFirestore.instance;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(backend: FirebaseAuthBackend())..restaurer(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, CongeProvider>(
          create: (_) => CongeProvider(firestore: db),
          update: (_, auth, prev) => prev!..suivre(auth.connecte),
        ),
        ChangeNotifierProxyProvider<AuthProvider, EmployeProvider>(
          create: (_) => EmployeProvider(firestore: db),
          update: (_, auth, prev) => prev!..suivre(auth.connecte),
        ),
      ],
      child: const MonSirhApp(),
    ),
  );
}

class MonSirhApp extends StatelessWidget {
  const MonSirhApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bleu = Color(0xFF1E6FD9);
    return MaterialApp(
      title: 'Mon SIRH',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: bleu, primary: bleu),
        scaffoldBackgroundColor: Colors.white,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7FAFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE6F5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE6F5)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: bleu,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
        ),
      ),
      home: Consumer<AuthProvider>(
        builder: (_, auth, __) =>
            auth.connecte ? const MainShell() : const LoginScreen(),
      ),
    );
  }
}
