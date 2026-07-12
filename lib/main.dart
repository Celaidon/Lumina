import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/login/login_screen.dart';
import 'screens/login/welcome_overlay.dart';
import 'screens/shell/main_shell.dart';
import 'state/app_state.dart';
import 'state/calendar_state.dart';
import 'theme/celadon_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const CeladonApp());
}

// ─── APP ROOT ────────────────────────────────────────────────────────────────

class CeladonApp extends StatefulWidget {
  const CeladonApp({super.key});
  @override
  State<CeladonApp> createState() => _CeladonAppState();
}

class _CeladonAppState extends State<CeladonApp> {
  final _appState = AppState.instance;
  late final StreamSubscription<User?> _authSub;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChange);
    // Listen for Firebase auth state — handles auto-login and logout
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _appState.setEmail(user.email ?? '');
        _appState.loadPrefs();  // load dark mode pref from Firestore
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _authSub.cancel();
    _appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() => setState(() {});

  ThemeData _buildTheme(bool dark) {
    final ct = dark ? CeladonTheme.dark : CeladonTheme.light;
    return ThemeData(
      fontFamily: 'Georgia',
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: ct.bg,
      cardColor: ct.surface,
      dividerColor: ct.border,
      colorScheme: dark
          ? ColorScheme.dark(
              primary: ct.sage,
              secondary: ct.terracotta,
              surface: ct.surface,
              onSurface: ct.textPrimary,
            )
          : ColorScheme.light(
              primary: ct.sage,
              secondary: ct.terracotta,
              surface: ct.surface,
              onSurface: ct.textPrimary,
            ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ct.surface,
        labelStyle: TextStyle(color: ct.textSecondary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: ct.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: ct.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: ct.sage, width: 1.5)),
      ),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = _appState.darkMode;

    return MaterialApp(
      title: 'Celadon',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(false),
      darkTheme: _buildTheme(true),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      // StreamBuilder reacts to login/logout in real-time
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: CeladonColors.cream,
              body: Center(child: CircularProgressIndicator(color: CeladonColors.sage)),
            );
          }
          final user = snap.data;
          if (user != null) {
            // Keep AppState in sync with current user
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_appState.userEmail.isEmpty) {
                _appState.setEmail(user.email ?? '');
                _appState.loadPrefs();
              }
            });
            return CalendarStateProvider(child: const MainShell());
          }
          return const LoginScreen();
        },
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/main') {
          final email = settings.arguments as String? ?? '';
          _appState.setEmail(email);
          return PageFlipRoute(
            page: CalendarStateProvider(child: const MainShell()),
            userName: email.split('@').first,
          );
        }
        return null;
      },
    );
  }
}
