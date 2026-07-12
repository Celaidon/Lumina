// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';

import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme/celadon_theme.dart';

// ── Profile / Settings sheet
class ProfileSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _ProfileSheetContent(),
    );
  }
}

class _ProfileSheetContent extends StatefulWidget {
  const _ProfileSheetContent();
  @override
  State<_ProfileSheetContent> createState() => _ProfileSheetContentState();
}

class _ProfileSheetContentState extends State<_ProfileSheetContent> {
  final _appState = AppState.instance;
  bool _resetting = false;
  final _newPassCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _resetError;
  String? _resetSuccess;

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.first.bytes != null) {
      _appState.setProfile(result.files.first.bytes);
      if (mounted) setState(() {});
    }
  }

  void _doResetPassword() async {
    final np = _newPassCtrl.text;
    final cp = _confirmCtrl.text;
    setState(() { _resetError = null; _resetSuccess = null; });
    if (np.length <= 5) { setState(() => _resetError = 'Password must be more than 5 characters'); return; }
    if (np != cp)       { setState(() => _resetError = 'Passwords do not match'); return; }
    final err = await AuthService.instance.resetPassword(np);
    if (!mounted) return;
    if (err != null) { setState(() => _resetError = err); return; }
    setState(() { _resetSuccess = 'Password updated ✔'; _resetting = false; });
    _newPassCtrl.clear(); _confirmCtrl.clear();
  }

  void _showContactDialog(BuildContext context, CeladonTheme ct) {
    const contactEmail = 'vanimishra0707@gmail.com';
    bool copied = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            decoration: BoxDecoration(
              color: ct.surfaceAlt,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: ct.shadow, blurRadius: 32, offset: const Offset(0, 12))],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon header
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A8FA0).withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent_rounded, size: 30, color: Color(0xFF6A8FA0)),
                ),
                const SizedBox(height: 16),
                Text(
                  'Contact Support',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ct.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Have a question, bug report, or feedback?\nReach out and we\'ll get back to you!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: ct.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 20),

                // Email card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: ct.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ct.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.email_rounded, size: 18, color: Color(0xFF6A8FA0)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          contactEmail,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ct.textPrimary,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Action buttons
                Row(
                  children: [
                    // Copy button
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          await Clipboard.setData(const ClipboardData(text: contactEmail));
                          setLocal(() => copied = true);
                          Future.delayed(const Duration(seconds: 2), () {
                            if (ctx.mounted) setLocal(() => copied = false);
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: copied
                                ? CeladonColors.sage.withAlpha(30)
                                : ct.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: copied ? CeladonColors.sage : ct.border,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                copied ? Icons.check_rounded : Icons.copy_rounded,
                                size: 14,
                                color: copied ? CeladonColors.sage : ct.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                copied ? 'Copied!' : 'Copy',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: copied ? CeladonColors.sage : ct.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Open mail app button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          html.window.open(
                            'mailto:$contactEmail?subject=Celadon%20App%20Support',
                            '_blank',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6A8FA0),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.open_in_new_rounded, size: 14, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                'Email App',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Close button
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Text(
                    'Close',
                    style: TextStyle(fontSize: 12, color: ct.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final ct    = context.ct;
    final dark  = _appState.darkMode;
    final bytes = _appState.profileBytes;
    final email = _appState.userEmail;
    final initial = email.isNotEmpty ? email[0].toUpperCase() : '?';
    final name    = email.split('@').first;

    return Container(
      decoration: BoxDecoration(
        color: ct.surfaceAlt,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: ct.shadow, blurRadius: 20)],
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(width: 36, height: 4, decoration: BoxDecoration(color: ct.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),

          // Avatar + name
          GestureDetector(
            onTap: _pickProfileImage,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CeladonColors.terracottaLight,
                    border: Border.all(color: CeladonColors.terracotta.withAlpha(140), width: 2.5),
                    image: bytes != null
                        ? DecorationImage(image: MemoryImage(bytes), fit: BoxFit.cover)
                        : null,
                  ),
                  child: bytes == null
                      ? Center(child: Text(initial, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: CeladonColors.terracotta)))
                      : null,
                ),
                Container(
                  width: 22, height: 22,
                  decoration: BoxDecoration(
                    color: CeladonColors.sage,
                    shape: BoxShape.circle,
                    border: Border.all(color: ct.surfaceAlt, width: 2),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, size: 12, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ct.textPrimary)),
          Text(email, style: const TextStyle(fontSize: 11, color: CeladonColors.mutedSage)),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickProfileImage,
            child: Text('Tap avatar to change photo', style: TextStyle(fontSize: 10, color: CeladonColors.sage.withAlpha(180))),
          ),
          const SizedBox(height: 20),

          Divider(color: ct.border, height: 1),
          const SizedBox(height: 8),

          // ── Reset password (expandable)
          _SheetTile(
            icon: Icons.lock_reset_rounded,
            label: 'Reset Password',
            color: CeladonColors.terracotta,
            fg: ct.textPrimary,
            trailing: Icon(_resetting ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 18, color: CeladonColors.mutedSage),
            onTap: () => setState(() { _resetting = !_resetting; _resetError = null; _resetSuccess = null; }),
          ),

          if (_resetting) ...[
            const SizedBox(height: 10),
            _MiniField(controller: _newPassCtrl, label: 'New password', obscure: true),
            const SizedBox(height: 8),
            _MiniField(controller: _confirmCtrl, label: 'Confirm password', obscure: true),
            if (_resetError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_resetError!, style: const TextStyle(fontSize: 10, color: Color(0xFFD96060))),
              ),
            if (_resetSuccess != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_resetSuccess!, style: TextStyle(fontSize: 10, color: CeladonColors.sage)),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: _doResetPassword,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: CeladonColors.inkBrown,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(child: Text('Update Password', style: TextStyle(fontSize: 12, color: CeladonColors.cream, fontWeight: FontWeight.w700))),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],

          Divider(color: ct.border, height: 1),

          // ── Theme toggle
          _SheetTile(
            icon: dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            label: dark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
            color: CeladonColors.sage,
            fg: ct.textPrimary,
            trailing: Switch(
              value: dark,
              activeThumbColor: CeladonColors.sage,
              onChanged: (_) { _appState.toggleDark(); setState(() {}); },
            ),
            onTap: () { _appState.toggleDark(); setState(() {}); },
          ),

          Divider(color: ct.border, height: 1),

          // ── Contact support
          _SheetTile(
            icon: Icons.support_agent_rounded,
            label: 'Contact Support',
            color: const Color(0xFF6A8FA0),
            fg: ct.textPrimary,
            onTap: () => _showContactDialog(context, ct),
          ),

          Divider(color: ct.border, height: 1),

          _SheetTile(
            icon: Icons.logout_rounded,
            label: 'Log Out',
            color: const Color(0xFFD96060),
            fg: const Color(0xFFD96060),
            onTap: () async {
              Navigator.pop(context);
              _appState.logout();  // also calls FirebaseAuth.signOut()
              // authStateChanges in CeladonApp will rebuild to LoginScreen
            },
          ),
        ],
      ),
    );
  }
}

class _SheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color fg;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _SheetTile({required this.icon, required this.label, required this.color, required this.fg, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, size: 18, color: CeladonColors.mutedSage),
      onTap: onTap,
    );
  }
}

class _MiniField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscure;
  const _MiniField({required this.controller, required this.label, this.obscure = false});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 13, color: CeladonColors.inkBrown),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11, color: CeladonColors.mutedSage),
        filled: true, fillColor: CeladonColors.cream,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: CeladonColors.ruleLine)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: CeladonColors.ruleLine)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: CeladonColors.sage, width: 1.5)),
      ),
    );
  }
}
