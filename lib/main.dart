import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'screens/splash_screen.dart';

/// Entry point for the Ledger application.
/// 
/// Responsible for:
/// 1. Initializing the Flutter bindings.
/// 2. Initializing the Supabase client (External Data Source).
/// 3. Launching the root widget.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Backend Connection
  // This must complete before the app runs to ensure AuthService is ready.
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const LedgerApp());
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ledger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F1715),
          primary: const Color(0xFF0F1715),
          surface: Colors.white,
          background: const Color(0xFFF9FAFB),
        ),
        // Applying refined typography foundations
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
          headlineMedium: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
          bodyLarge: TextStyle(fontWeight: FontWeight.w400, color: Color(0xFF495057)),
          bodyMedium: TextStyle(fontWeight: FontWeight.w400, color: Color(0xFF495057)),
          labelLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
        ),
      ),
      // SplashScreen handles initial routing based on Auth state.
      home: const SplashScreen(),
    );
  }
}
