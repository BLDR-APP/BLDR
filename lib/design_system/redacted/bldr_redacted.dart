import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

export 'package:skeletonizer/skeletonizer.dart'
    show Skeleton, Bone, BoneMock;

/// BLDR Redacted Loading System v1.0 — envolve o widget **real** e o mostra
/// como "redacted" (ossos com shimmer) enquanto [loading].
///
/// - O [child] é o mesmo layout do conteúdo, alimentado com dados fictícios
///   constantes (nunca use case, analytics ou navegação). Toques ficam
///   bloqueados enquanto redacted.
/// - Anti-flicker: o osso só aparece se o carregamento passar de
///   [revealDelay]; antes disso o layout fica reservado e invisível. Se o
///   dado chegar nesse intervalo, o conteúdo entra na hora (sem osso).
/// - Sem duração mínima: [minVisible] é 0 por padrão (Rev 2.1 — o conteúdo
///   real nunca espera timer do osso). A troca osso → conteúdo é um
///   cross-fade de [switchDuration] em que o conteúdo já está visível.
/// - Movimento reduzido: osso estático, sem shimmer nem cross-fade.
/// - Leitor de tela: um único "Carregando" por seção.
class BldrRedacted extends StatefulWidget {
  const BldrRedacted({
    super.key,
    required this.loading,
    required this.child,
    this.revealDelay = const Duration(milliseconds: 150),
    this.minVisible = Duration.zero,
  });

  final bool loading;
  final Widget child;
  final Duration revealDelay;
  final Duration minVisible;

  static const shimmerDuration = Duration(milliseconds: 1600);

  /// Cross-fade osso → conteúdo (referência 120–180 ms; não é espera).
  static const switchDuration = Duration(milliseconds: 150);

  @override
  State<BldrRedacted> createState() => _BldrRedactedState();
}

enum _Phase { content, pending, redacted }

class _BldrRedactedState extends State<BldrRedacted> {
  _Phase _phase = _Phase.content;
  DateTime? _shownAt;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.loading) _startPending();
  }

  @override
  void didUpdateWidget(BldrRedacted old) {
    super.didUpdateWidget(old);
    if (widget.loading == old.loading) return;
    widget.loading ? _startPending() : _finish();
  }

  void _startPending() {
    _timer?.cancel();
    if (_phase == _Phase.redacted) return;
    // Sem atraso (skeleton da Home): osso já no primeiro frame. A fase
    // `pending` desenha o conteúdo com Opacity 0 — com revealDelay zero isso
    // gerava um frame (ou vários, com a thread ocupada) só com o fundo preto
    // e a NavBar.
    if (widget.revealDelay <= Duration.zero) {
      _phase = _Phase.redacted;
      _shownAt = DateTime.now();
      return;
    }
    _phase = _Phase.pending;
    _timer = Timer(widget.revealDelay, () {
      if (!mounted || !widget.loading) return;
      setState(() {
        _phase = _Phase.redacted;
        _shownAt = DateTime.now();
      });
    });
  }

  void _finish() {
    _timer?.cancel();
    if (_phase != _Phase.redacted) {
      _phase = _Phase.content;
      return;
    }
    if (widget.minVisible <= Duration.zero) {
      _phase = _Phase.content;
      return;
    }
    final elapsed = DateTime.now().difference(_shownAt!);
    final wait = widget.minVisible - elapsed;
    if (wait <= Duration.zero) {
      _phase = _Phase.content;
      return;
    }
    _timer = Timer(wait, () {
      if (mounted && !widget.loading) {
        setState(() => _phase = _Phase.content);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    final busy = _phase != _Phase.content;
    final skeleton = Skeletonizer(
      enabled: busy,
      ignoreContainers: true,
      enableSwitchAnimation: !reduced,
      switchAnimationConfig: const SwitchAnimationConfig(
          duration: BldrRedacted.switchDuration),
      effect: reduced
          ? const SolidColorEffect(color: BldrColorsV2.redactedBone)
          : const ShimmerEffect(
              baseColor: BldrColorsV2.redactedBone,
              highlightColor: BldrColorsV2.redactedHighlight,
              duration: BldrRedacted.shimmerDuration,
            ),
      child: widget.child,
    );
    if (!busy) return skeleton;
    return Semantics(
      label: AppLocalizations.of(context).common_loading,
      container: true,
      child: ExcludeSemantics(
        child: _phase == _Phase.pending
            // Layout reservado, invisível: sem salto quando o conteúdo ou o
            // osso aparecer.
            ? Opacity(opacity: 0, child: skeleton)
            : skeleton,
      ),
    );
  }
}
