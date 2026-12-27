import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/features/app_version/domain/app_version_repository.dart';
import 'package:bldr_fitness/features/auth/presentation/login_screen/login_screen.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/dashboard.dart';
import 'package:bldr_fitness/shared/presentation/onboarding_flow/onboarding_flow.dart';
import 'package:bldr_fitness/shared/presentation/splash_screen/bldr_animated_splash.dart';
import 'package:bldr_fitness/shared/presentation/splash_screen/bldr_home_skeleton.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/widgets/force_update_dialog.dart';

/// Resolves the first app destination after the animated splash
/// ([BldrAnimatedSplash], shown by AppLoader). While it resolves, a signed-in
/// user sees the Home skeleton (Figma 44:200): immediately if the splash
/// already revealed it, otherwise after 150 ms (no flash on fast paths).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _skeleton = BldrSplashHandoff.skeletonVisible;
  Timer? _skeletonTimer;

  @override
  void initState() {
    super.initState();
    if (!_skeleton) {
      _skeletonTimer = Timer(const Duration(milliseconds: 150), () {
        if (mounted &&
            Supabase.instance.client.auth.currentSession != null) {
          setState(() => _skeleton = true);
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _openNextScreen());
  }

  @override
  void dispose() {
    _skeletonTimer?.cancel();
    BldrSplashHandoff.skeletonVisible = false;
    super.dispose();
  }

  Future<void> _openNextScreen() async {
    try {
      // Tetos: rede lenta no aparelho nunca prende o skeleton.
      final needsUpdate = await getIt<ShouldForceUpdate>()()
          .then((r) => r.valueOrNull ?? false)
          .timeout(const Duration(seconds: 4), onTimeout: () => false)
          .catchError((_) => false);
      if (!mounted) return;

      if (needsUpdate) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const ForceUpdateDialog(),
        );
        return;
      }

      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
        _replaceWith(const LoginScreen());
        return;
      }

      Map<String, dynamic>? profile;
      var profileRead = true;
      try {
        profile = await Supabase.instance.client
            .from('user_profiles')
            .select('onboarding_completed')
            .eq('id', session.user.id)
            .maybeSingle()
            .timeout(const Duration(seconds: 6));
      } catch (_) {
        profileRead = false;
      }
      if (!mounted) return;
      // Sessão válida + perfil ilegível (timeout/rede): Home com fallback,
      // nunca Login nem tela parada. A Home revalida as próprias seções.
      _replaceWith(
        !profileRead || profile?['onboarding_completed'] == true
            ? const Dashboard()
            : const OnboardingFlow(),
      );
    } catch (_) {
      if (mounted) _replaceWith(const LoginScreen());
    }
  }

  void _replaceWith(Widget page) {
    _skeletonTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ));

    // Obsidian (same as the splash) or the Home skeleton — never a spinner.
    return Scaffold(
      backgroundColor: BldrSplashColorsV2.obsidian,
      body: _skeleton ? const BldrHomeSkeleton() : null,
    );
  }
}
