import 'package:flutter/material.dart';
import 'api.dart';
import 'screens/accueil.dart';

/// Couleurs Perfoventur (à ajuster sur le logo exact).
class Couleurs {
  static const principal = Color(0xFF0B2545);
  static const accent = Color(0xFFF28C28);
  static const fond = Color(0xFFF5F7FA);
}

final api = PerfoventurApi();

void main() => runApp(const PerfoventurApp());

class PerfoventurApp extends StatelessWidget {
  const PerfoventurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perfoventur',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Couleurs.principal,
          primary: Couleurs.principal,
          secondary: Couleurs.accent,
        ),
        scaffoldBackgroundColor: Couleurs.fond,
        appBarTheme: const AppBarTheme(
          backgroundColor: Couleurs.principal,
          foregroundColor: Colors.white,
        ),
      ),
      home: const EcranAccueil(),
    );
  }
}
