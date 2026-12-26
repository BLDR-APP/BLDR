import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_v2_outcomes.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// C1 — aplica o username opcional do cadastro na primeira sessão
/// confirmada, por qualquer caminho: código, link legado, reinício do app
/// ou confirmação em outro aparelho. Idempotente (o servidor nunca
/// sobrescreve um username existente e o pedido é removido depois de
/// resolvido). Conflito ou formato inválido → aviso único; falha de rede →
/// pedido mantido e nova tentativa na próxima sessão (nada se perde).
class PendingUsernameListener extends StatefulWidget {
  const PendingUsernameListener({
    super.key,
    required this.repository,
    required this.claim,
    required this.controller,
    required this.child,
  });

  final AuthRepository repository;
  final ClaimRequestedUsername claim;
  final ToastController controller;
  final Widget child;

  /// Pede nova tentativa (ex.: logo depois que o onboarding cria o perfil).
  static final ValueNotifier<int> _recheck = ValueNotifier<int>(0);
  static void recheck() => _recheck.value++;

  @override
  State<PendingUsernameListener> createState() =>
      _PendingUsernameListenerState();
}

class _PendingUsernameListenerState extends State<PendingUsernameListener> {
  StreamSubscription<AuthUser?>? _sub;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.repository.authStateChanges.listen(_onUser);
    PendingUsernameListener._recheck.addListener(_onRecheck);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _onUser(widget.repository.currentUser));
  }

  void _onRecheck() => _onUser(widget.repository.currentUser);

  Future<void> _onUser(AuthUser? user) async {
    if (_running || user == null) return;
    if (!user.emailConfirmed || user.requestedUsername == null) return;
    _running = true;
    try {
      final r = await widget.claim();
      final outcome = r.valueOrNull;
      if (!mounted || outcome == null) return;
      final l = AppLocalizations.of(context);
      final message = switch (outcome) {
        UsernameClaimOutcome.taken => l.auth2_username_taken,
        UsernameClaimOutcome.invalid => l.auth2_username_not_applied,
        _ => null,
      };
      if (message != null) {
        widget.controller.show(ToastRequest(
            variant: ToastVariant.warning,
            message: message,
            dedupeKey: 'auth-username'));
      }
    } finally {
      _running = false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    PendingUsernameListener._recheck.removeListener(_onRecheck);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
