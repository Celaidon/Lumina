import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'login_form.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ─── LOGIN SCREEN ────────────────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  // ── Controllers
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _formKey      = GlobalKey<FormState>();
  bool _isSignUp      = false;
  bool _obscure       = true;
  String? _error;

  // ── Subtle fade-in animation for the form
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final email    = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final svc      = AuthService.instance;
    final err      = _isSignUp
        ? await svc.signUp(email, password)
        : await svc.signIn(email, password);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    // Navigation is handled reactively by StreamBuilder in CeladonApp
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 600;

    return Scaffold(
      backgroundColor: const Color(0xFF2C1206),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Full-screen background image
          Image.asset(
            'assets/main_screen.png',
            fit: isWide ? BoxFit.cover : BoxFit.contain,
            alignment: Alignment.center,
          ),

          // ── Login form in the empty center/bottom area of the illustration
          FadeTransition(
            opacity: _fade,
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: size.height * 0.38,
                    left: isWide ? size.width * 0.10 : size.width * 0.08,
                    right: isWide ? size.width * 0.10 : size.width * 0.08,
                    bottom: size.height * 0.16,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: LoginForm(
                      formKey: _formKey,
                      emailCtrl: _emailCtrl,
                      passCtrl: _passCtrl,
                      isSignUp: _isSignUp,
                      obscure: _obscure,
                      error: _error,
                      onToggleMode: () => setState(() => _isSignUp = !_isSignUp),
                      onToggleObscure: () => setState(() => _obscure = !_obscure),
                      onSubmit: _submit,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
