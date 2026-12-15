import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'data/auth_service.dart';
import 'data/firebase_env.dart';
import 'data/firebase_share_repo.dart';
import 'data/repository.dart';
import 'data/theme_settings.dart';
import 'ui/auth/auth_gate.dart';
import 'ui/phone_frame.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final savedId = await ThemeSettings.get();
  final savedMode = await ThemeSettings.getMode();
  BaytiColors.applyPreset(presetById(savedId));
  final inviteCode = Uri.base.queryParameters['code'];

  await Firebase.initializeApp(options: FirebaseEnv.currentPlatform);

  final authError = await _ensureAnonymousSession();

  final shareRepo = FirebaseShareRepo();
  final repo = ListRepository(share: shareRepo);
  final auth = AuthService();

  if (authError != null) {
    runApp(_AuthBootstrapErrorApp(
      message: authError,
      onRetry: () async {
        final again = await _ensureAnonymousSession();
        if (again == null) {
          runApp(BaytiApp(
            initialPresetId: savedId,
            initialThemeMode: savedMode,
            initialInviteCode: inviteCode,
            repo: repo,
            shareRepo: shareRepo,
            auth: auth,
          ));
        } else {
          runApp(_AuthBootstrapErrorApp(message: again, onRetry: () {}));
        }
      },
    ));
    return;
  }

  runApp(BaytiApp(
    initialPresetId: savedId,
    initialThemeMode: savedMode,
    initialInviteCode: inviteCode,
    repo: repo,
    shareRepo: shareRepo,
    auth: auth,
  ));
}

Future<String?> _ensureAnonymousSession() async {
  final existing = FirebaseAuth.instance.currentUser;
  if (existing != null) {
    debugPrint('[AUTH] reusing existing session uid=${existing.uid}');
    return null;
  }
  try {
    final cred = await FirebaseAuth.instance
        .signInAnonymously()
        .timeout(const Duration(seconds: 10));
    debugPrint('[AUTH] signed in anonymously uid=${cred.user?.uid}');
    return null;
  } on FirebaseAuthException catch (e) {
    debugPrint('[AUTH] FirebaseAuthException code=${e.code} message=${e.message}');
    return 'auth failed: ${e.code}';
  } on TimeoutException {
    debugPrint('[AUTH] signInAnonymously timed out after 10s');
    return 'auth timed out';
  } catch (e) {
    debugPrint('[AUTH] unexpected error: $e');
    return 'auth failed: $e';
  }
}

class _AuthBootstrapErrorApp extends StatelessWidget {
  const _AuthBootstrapErrorApp({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48),
                const SizedBox(height: 12),
                Text(
                  'تعذّر تسجيل الدخول للخدمة',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ChangeNotifier so pushed routes (e.g. the settings swatch picker) can
/// listen via AnimatedBuilder. findAncestorStateOfType did NOT register
/// a dependency, so after calling setPreset the swatch selection
/// indicator never moved — looked like the theme wasn't changing at all.
class BaytiAppController extends ChangeNotifier {
  BaytiAppController(this._presetId, this._mode);

  String _presetId;
  ThemeMode _mode;

  String get presetId => _presetId;
  ThemeMode get themeMode => _mode;

  Future<void> setPreset(String id) async {
    if (id == _presetId) return;
    _presetId = id;
    BaytiColors.applyPreset(presetById(id));
    notifyListeners();
    await ThemeSettings.set(id);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await ThemeSettings.setMode(mode);
  }
}

class BaytiApp extends StatefulWidget {
  const BaytiApp({
    super.key,
    required this.initialPresetId,
    required this.initialThemeMode,
    required this.repo,
    required this.shareRepo,
    required this.auth,
    this.initialInviteCode,
  });
  final String initialPresetId;
  final ThemeMode initialThemeMode;
  final String? initialInviteCode;
  final ListRepository repo;
  final FirebaseShareRepo shareRepo;
  final AuthService auth;

  static BaytiAppController of(BuildContext context) =>
      context.findAncestorStateOfType<_BaytiAppState>()!._controller;

  static FirebaseShareRepo shareRepoOf(BuildContext context) =>
      context.findAncestorStateOfType<_BaytiAppState>()!.widget.shareRepo;

  @override
  State<BaytiApp> createState() => _BaytiAppState();
}

class _BaytiAppState extends State<BaytiApp> {
  late final BaytiAppController _controller = BaytiAppController(
    widget.initialPresetId,
    widget.initialThemeMode,
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'بيتي',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(brightness: Brightness.light),
      darkTheme: buildAppTheme(brightness: Brightness.dark),
      themeMode: _controller.themeMode,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: PhoneFrame(
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: child ?? const SizedBox(),
          ),
        ),
      ),
      home: AuthGate(
        auth: widget.auth,
        repo: widget.repo,
        autoJoinCode: widget.initialInviteCode,
      ),
    );
  }
}