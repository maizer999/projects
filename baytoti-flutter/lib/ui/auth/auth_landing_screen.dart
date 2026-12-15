import 'package:flutter/material.dart';

import '../../data/auth_service.dart';
import '../../data/repository.dart';
import '../landing_screen.dart';
import '../theme.dart';
import 'signin_screen.dart';
import 'signup_screen.dart';

class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({
    super.key,
    required this.auth,
    required this.repo,
  });

  final AuthService auth;
  final ListRepository repo;

  void _continueAsGuest(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => LandingScreen(repo: repo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = context.bPrimary;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: context.bPrimarySoft,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(Icons.home_rounded, size: 46, color: primary),
              ),
              const SizedBox(height: 20),
              Text(
                'بيتي',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: context.bPrimaryDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'قوائم المشتريات والنواقص لكل أفراد البيت',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: context.bPrimaryDark.withValues(alpha: 0.65),
                ),
              ),
              const Spacer(flex: 2),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          SignupScreen(auth: auth, repo: repo),
                    ),
                  ),
                  child: const Text('إنشاء حساب جديد'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          SigninScreen(auth: auth, repo: repo),
                    ),
                  ),
                  child: const Text('لديّ حساب — دخول'),
                ),
              ),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => _continueAsGuest(context),
                child: const Text('المتابعة كضيف'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
