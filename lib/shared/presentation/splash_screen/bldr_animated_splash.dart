import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:bldr_fitness/shared/presentation/splash_screen/bldr_home_skeleton.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Passagem de estado entre a splash animada (AppLoader) e a rota
/// [SplashScreen]: se a splash já revelou o skeleton da Home, a rota o mantém
/// na tela sem atraso (sem piscar).
abstract final class BldrSplashHandoff {
  static bool skeletonVisible = false;
}

/// Splash & Loading V2 — fluxo "Final · Encaixe + Reflexo"
/// (Figma 44:182 → 44:188 → 44:194 → 44:200 → 44:243).
///
/// 1. BL/DR separados (25%) e aura em 0.
/// 2. Encaixe: 340 ms easeOutBack; aura 240 px · 0,28.
/// 3. Reflexo metálico mascarado no monograma: 440 ms easeInOut; aura
///    310 px · 0,55.
/// 4. Fade-out de 180 ms (easeOut) revelando o skeleton da Home se ainda
///    estiver carregando.
///
/// Só transform/opacity/shader (GPU). O bootstrap roda em paralelo; nada
/// aqui espera dado. Movimento reduzido: sem deslocamento nem reflexo,
/// apenas fade.
class BldrAnimatedSplash extends StatefulWidget {
  const BldrAnimatedSplash({
    super.key,
    required this.bootstrapReady,
    required this.onCompleted,
    required this.hasSession,
  });

  final bool bootstrapReady;
  final VoidCallback onCompleted;

  /// Consultado ao fim do reflexo: com sessão, o que fica por baixo durante
  /// a espera é o skeleton da Home; sem sessão, o monograma permanece.
  final bool Function() hasSession;

  static const lockDuration = Duration(milliseconds: 340);
  static const shimmerDuration = Duration(milliseconds: 440);
  static const exitDuration = Duration(milliseconds: 180);

  // Geometria do frame (440 × 956): monograma final 86 × 111.
  static const monogramSize = Size(86, 111);
  static const blStart = Offset(-22, -16);
  static const drStart = Offset(22, 16);

  @override
  State<BldrAnimatedSplash> createState() => _BldrAnimatedSplashState();
}

class _BldrAnimatedSplashState extends State<BldrAnimatedSplash>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: BldrAnimatedSplash.lockDuration + BldrAnimatedSplash.shimmerDuration,
  );
  late final AnimationController _exit =
      AnimationController(vsync: this, duration: BldrAnimatedSplash.exitDuration);

  static final double _lockEnd = BldrAnimatedSplash.lockDuration.inMilliseconds /
      (BldrAnimatedSplash.lockDuration + BldrAnimatedSplash.shimmerDuration)
          .inMilliseconds;

  late final Animation<double> _lock = CurvedAnimation(
      parent: _intro, curve: Interval(0, _lockEnd, curve: Curves.easeOutBack));
  late final Animation<double> _lockLinear =
      CurvedAnimation(parent: _intro, curve: Interval(0, _lockEnd, curve: Curves.easeOut));
  late final Animation<double> _shine = CurvedAnimation(
      parent: _intro, curve: Interval(_lockEnd, 1, curve: Curves.easeInOut));
  late final Animation<double> _fade =
      CurvedAnimation(parent: _exit, curve: Curves.easeOut);

  bool _introDone = false;
  bool _showSkeleton = false;
  bool _delivered = false;

  @override
  void initState() {
    super.initState();
    BldrSplashHandoff.skeletonVisible = false;
    // Começa depois do primeiro frame pintado (sem disputar o frame 0).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _intro.forward().whenComplete(_onIntroDone);
    });
  }

  @override
  void didUpdateWidget(covariant BldrAnimatedSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.bootstrapReady && widget.bootstrapReady) _maybeExit();
  }

  void _onIntroDone() {
    if (!mounted) return;
    _introDone = true;
    if (!widget.bootstrapReady && widget.hasSession()) {
      // Dados ainda carregando: skeleton imediatamente por baixo do fade.
      setState(() => _showSkeleton = true);
      BldrSplashHandoff.skeletonVisible = true;
      _exit.forward();
      return;
    }
    _maybeExit();
  }

  Future<void> _maybeExit() async {
    if (!_introDone || !widget.bootstrapReady || _delivered) return;
    _delivered = true;
    await _exit.forward().orCancel.catchError((_) {});
    if (!mounted) return;
    // Entregue depois do frame: nunca setState no ancestral durante o build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCompleted();
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    return ColoredBox(
      color: BldrSplashColorsV2.obsidian,
      child: Stack(fit: StackFit.expand, children: [
        if (_showSkeleton) const BldrHomeSkeleton(),
        FadeTransition(
          opacity: ReverseAnimation(_fade),
          child: ColoredBox(
            color: BldrSplashColorsV2.obsidian,
            child: Center(
              child: AnimatedBuilder(
                animation: _intro,
                builder: (_, __) => _composition(reduced),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _composition(bool reduced) {
    final l = _lock.value; // pode passar de 1 (overshoot)
    final lin = _lockLinear.value.clamp(0.0, 1.0);
    final s = _shine.value;
    // Aura: 180·0 → 240·0,28 → 310·0,55.
    final bloomSize = s > 0 ? ui.lerpDouble(240, 310, s)! : ui.lerpDouble(180, 240, lin)!;
    final bloomOpacity = s > 0 ? ui.lerpDouble(0.28, 0.55, s)! : 0.28 * lin;
    final letterOpacity = ui.lerpDouble(0.25, 1, lin)!;
    final offsetT = reduced ? 1.0 : l;
    Offset at(Offset start) => Offset.lerp(start, Offset.zero, offsetT)!;

    return Semantics(
      label: 'BLDR',
      image: true,
      child: SizedBox(
        width: 310,
        height: 310,
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          _Bloom(size: bloomSize, opacity: bloomOpacity),
          SizedBox.fromSize(
            size: BldrAnimatedSplash.monogramSize,
            child: Stack(clipBehavior: Clip.none, children: [
              Opacity(
                opacity: letterOpacity,
                child: Stack(clipBehavior: Clip.none, children: [
                  Transform.translate(offset: at(BldrAnimatedSplash.blStart), child: const _Letter.bl()),
                  Transform.translate(offset: at(BldrAnimatedSplash.drStart), child: const _Letter.dr()),
                ]),
              ),
              if (!reduced && s > 0)
                _Shimmer(progress: s),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter.bl() : asset = 'assets/images/splash/bldr_monogram_bl.svg';
  const _Letter.dr() : asset = 'assets/images/splash/bldr_monogram_dr.svg';
  final String asset;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        asset,
        width: BldrAnimatedSplash.monogramSize.width,
        height: BldrAnimatedSplash.monogramSize.height,
      );
}

/// Gold Subtle Bloom: radial #D4AF37 24% → 9% → 0%, blur 56 (σ 28).
class _Bloom extends StatelessWidget {
  const _Bloom({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    if (opacity <= 0) return const SizedBox.shrink();
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28, tileMode: TileMode.decal),
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                BldrSplashColorsV2.bloomInner,
                BldrSplashColorsV2.bloomMid,
                BldrSplashColorsV2.bloomOuter,
              ],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
      ),
    );
  }
}

/// Metallic Shimmer Layer: feixe de 42 px girado 28°, mascarado pelo
/// monograma (srcATop sobre uma cópia do BL/DR encaixado). Centro do feixe
/// vai de (−128,1; 52,0) a (111,9; 72,0) no quadro 86 × 111 (44:315 → 44:320).
class _Shimmer extends StatelessWidget {
  const _Shimmer({required this.progress});
  final double progress;

  static const _from = Offset(-128.1, 51.98);
  static const _to = Offset(111.9, 71.98);
  static const _width = 42.0;
  static const _angle = 28 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final c = Offset.lerp(_from, _to, progress)!;
    final dir = Offset(math.cos(_angle), math.sin(_angle)) * (_width / 2);
    return IgnorePointer(
      child: Opacity(
        opacity: 0.92,
        child: ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (_) => ui.Gradient.linear(
            c - dir,
            c + dir,
            const [
              BldrSplashColorsV2.beamEdge,
              BldrSplashColorsV2.beamWarm,
              BldrSplashColorsV2.beamCore,
              BldrSplashColorsV2.beamEdge,
            ],
            const [0, 0.45, 0.55, 1],
          ),
          child: const Stack(children: [_Letter.bl(), _Letter.dr()]),
        ),
      ),
    );
  }
}
