import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/celadon_theme.dart';
import 'profile_sheet.dart';

// ── Profile Avatar button
class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({super.key});

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  final _appState = AppState.instance;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_rebuild);
  }

  @override
  void dispose() {
    _appState.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final ct = context.ct;
    final bytes   = _appState.profileBytes;
    final initial = _appState.userEmail.isNotEmpty
        ? _appState.userEmail[0].toUpperCase()
        : '?';

    return GestureDetector(
      onTap: () => ProfileSheet.show(context),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ct.terracottaLight,
            border: Border.all(color: ct.terracotta.withAlpha(120), width: 2),
            image: bytes != null
                ? DecorationImage(image: MemoryImage(bytes), fit: BoxFit.cover)
                : null,
            boxShadow: [BoxShadow(color: ct.shadow, blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: bytes == null
              ? Center(child: Text(initial, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ct.terracotta)))
              : null,
        ),
      ),
    );
  }
}
