import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/auth_service.dart';
import '../../data/repository.dart';
import '../landing_screen.dart';
import 'auth_landing_screen.dart';

/// Chooses between the auth landing and the app landing based on the current
/// Firebase user. Anonymous users (the default on first launch) see the auth
/// landing, which still exposes a "continue as guest" option.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.repo,
    this.autoJoinCode,
  });

  final AuthService auth;
  final ListRepository repo;
  final String? autoJoinCode;

  @override
  Widget build(BuildContext context) {
    // Deep-link join bypasses the auth screen so the invite flow still works.
    if (autoJoinCode != null && autoJoinCode!.isNotEmpty) {
      return LandingScreen(repo: repo, autoJoinCode: autoJoinCode);
    }
    return StreamBuilder<User?>(
      stream: auth.userChanges,
      initialData: auth.currentUser,
      builder: (ctx, snap) {
        final user = snap.data;
        if (user != null && !user.isAnonymous) {
          return LandingScreen(repo: repo);
        }
        return AuthLandingScreen(auth: auth, repo: repo);
      },
    );
  }
}
