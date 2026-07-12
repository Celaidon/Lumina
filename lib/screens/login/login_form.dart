import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';

// ── Login form (notebook page interior)
// Renamed from the private `_LoginForm` so it can be used from login_screen.dart.
class LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final bool isSignUp;
  final bool obscure;
  final String? error;
  final VoidCallback onToggleMode;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  const LoginForm({
    super.key,
    required this.formKey, required this.emailCtrl, required this.passCtrl,
    required this.isSignUp, required this.obscure, this.error,
    required this.onToggleMode, required this.onToggleObscure, required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F3E9).withAlpha(230),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(60), blurRadius: 24, offset: const Offset(0, 8)),
        ],
        border: Border.all(color: const Color(0xFFD4A84B).withAlpha(80), width: 1.5),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        isSignUp ? 'New Entry' : 'Welcome Back',
                        style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700,
                          color: CeladonColors.inkBrown,
                        ),
                      ),
                      Text(
                        isSignUp ? 'Create your account' : 'Sign in to continue',
                        style: const TextStyle(fontSize: 12, color: CeladonColors.mutedSage),
                      ),
                      const SizedBox(height: 32),

                      // Email
                      _NotebookField(
                        controller: emailCtrl,
                        label: 'Email',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Email required';
                          if (!v.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Password
                      _NotebookField(
                        controller: passCtrl,
                        label: 'Password',
                        icon: Icons.lock_outline_rounded,
                        obscure: obscure,
                        suffix: GestureDetector(
                          onTap: onToggleObscure,
                          child: Icon(
                            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            size: 16, color: CeladonColors.mutedSage,
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Password required';
                          if (v.length <= 5) return 'Must be more than 5 characters';
                          return null;
                        },
                      ),

                      if (error != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDE8E8),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFD96060).withAlpha(80)),
                          ),
                          child: Text(error!, style: const TextStyle(fontSize: 11, color: Color(0xFFD96060))),
                        ),
                      ],

                      const SizedBox(height: 28),

                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        child: GestureDetector(
                          onTap: onSubmit,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: CeladonColors.inkBrown,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [BoxShadow(color: CeladonColors.inkBrown.withAlpha(80), blurRadius: 8, offset: const Offset(0, 3))],
                            ),
                            child: Center(
                              child: Text(
                                isSignUp ? 'Create Account →' : 'Open My Journal →',
                                style: const TextStyle(fontSize: 14, color: CeladonColors.cream, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Toggle login/signup
                      Center(
                        child: GestureDetector(
                          onTap: onToggleMode,
                          child: Text.rich(
                            TextSpan(
                              text: isSignUp ? 'Already have an account? ' : 'New here? ',
                              style: const TextStyle(fontSize: 11, color: CeladonColors.mutedSage),
                              children: [
                                TextSpan(
                                  text: isSignUp ? 'Sign in' : 'Sign up',
                                  style: const TextStyle(color: CeladonColors.sage, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

// ── Notebook input field
class _NotebookField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final String? Function(String?)? validator;

  const _NotebookField({
    required this.controller, required this.label, required this.icon,
    this.obscure = false, this.keyboardType, this.suffix, this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 13, color: CeladonColors.inkBrown),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, color: CeladonColors.mutedSage),
        prefixIcon: Icon(icon, size: 16, color: CeladonColors.mutedSage),
        suffixIcon: suffix != null ? Padding(padding: const EdgeInsets.only(right: 8), child: suffix) : null,
        filled: true,
        fillColor: CeladonColors.cream,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: CeladonColors.ruleLine)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: CeladonColors.ruleLine)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: CeladonColors.inkBrown, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD96060))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD96060), width: 1.5)),
        errorStyle: const TextStyle(fontSize: 9, color: Color(0xFFD96060)),
      ),
    );
  }
}
