import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bldr_fitness/core/constants/onboarding_constants.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/routes/app_routes.dart';
import 'package:bldr_fitness/services/user_service.dart';

/// Links oficiais dos documentos (os mesmos do cadastro anterior).
const kBldrTermsUrl = 'https://www.bldrapp.com.br/termos';
const kBldrPrivacyUrl = 'https://www.bldrapp.com.br/privacidade';

/// Destino pós-autenticação — MESMA regra das telas anteriores:
/// onboarding concluído → dashboard (o login por e-mail também confere a
/// versão do onboarding); não concluído ou erro → onboarding.
abstract final class AuthNavigator {
  /// Substituível nos testes (sem Supabase).
  static Future<String> Function({required bool checkVersion}) resolveRoute =
      _defaultResolve;

  static Future<String> _defaultResolve({required bool checkVersion}) async {
    try {
      final users = getIt<UserService>();
      final completed = await users.hasCompletedOnboarding();
      if (!completed) return AppRoutes.onboardingFlow;
      if (!checkVersion) return AppRoutes.dashboard;
      final version = await users.getOnboardingVersion();
      return shouldRedoOnboarding(version)
          ? AppRoutes.onboardingFlow
          : AppRoutes.dashboard;
    } catch (_) {
      return AppRoutes.onboardingFlow;
    }
  }

  /// Substitui toda a pilha de autenticação pelo destino.
  static Future<void> afterAuth(BuildContext context,
      {bool checkVersion = true}) async {
    final route = await resolveRoute(checkVersion: checkVersion);
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
  }

  static Future<bool> openUrl(String url) async {
    try {
      return await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
