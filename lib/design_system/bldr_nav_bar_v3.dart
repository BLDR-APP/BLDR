import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ios_liquid_glass/ios_liquid_glass.dart';

import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Estado de minimização da NavBar v3 (docs/redesign/NAVBAR_V2.md §5).
///
/// Só a rolagem vertical principal de cada aba, marcada com
/// [BldrNavScrollSource], alimenta o controlador. Também expande ao voltar
/// ao app.
class BldrNavBarController extends ChangeNotifier with WidgetsBindingObserver {
  BldrNavBarController() {
    WidgetsBinding.instance.addObserver(this);
  }

  /// Distância rolada para baixo até minimizar.
  static const double minimizeAfter = 24;

  /// Distância rolada para cima até expandir.
  static const double expandAfter = 12;

  /// Deslocamento mínimo do conteúdo para poder minimizar.
  static const double minOffset = 56;

  bool _minimized = false;
  double _accumulated = 0;

  bool get minimized => _minimized;

  /// Recebe um passo de rolagem (positivo = conteúdo descendo).
  void handleScroll({
    required double delta,
    required double pixels,
    required double maxExtent,
  }) {
    if (maxExtent < 1 || pixels <= 0) {
      expand();
      return;
    }
    // Repique do iOS no fim da lista não conta como rolar para cima.
    if (pixels > maxExtent || delta == 0) return;
    if ((delta > 0) != (_accumulated > 0)) _accumulated = 0;
    _accumulated += delta;
    if (!_minimized && _accumulated >= minimizeAfter && pixels > minOffset) {
      _set(true);
    } else if (_minimized && _accumulated <= -expandAfter) {
      _set(false);
    }
  }

  /// Filtro das notificações: só profundidade 0 e eixo vertical.
  bool handleNotification(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollUpdateNotification && n.scrollDelta != null) {
      handleScroll(
        delta: n.scrollDelta!,
        pixels: n.metrics.pixels,
        maxExtent: n.metrics.maxScrollExtent,
      );
    } else if (n is OverscrollNotification && n.overscroll < 0) {
      expand();
    }
    return false;
  }

  void expand() {
    _accumulated = 0;
    _set(false);
  }

  void _set(bool value) {
    _accumulated = 0;
    if (_minimized == value) return;
    _minimized = value;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) expand();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Disponibiliza o [BldrNavBarController] para as abas.
class BldrNavBarScope extends InheritedNotifier<BldrNavBarController> {
  const BldrNavBarScope({
    super.key,
    required BldrNavBarController controller,
    required super.child,
  }) : super(notifier: controller);

  static BldrNavBarController? maybeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<BldrNavBarScope>()
      ?.notifier;
}

/// Marca a rolagem principal de uma aba. Colocar logo acima do scrollable
/// vertical principal: listas internas (profundidade > 0), carrosséis
/// horizontais e sheets não afetam a barra.
class BldrNavScrollSource extends StatelessWidget {
  final Widget child;

  const BldrNavScrollSource({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) =>
          BldrNavBarScope.maybeOf(context)?.handleNotification(n) ?? false,
      child: child,
    );
  }
}

/// NavBar v3 — Liquid Glass (Figma 101:236), minimiza no scroll.
///
/// Expandida: pílula 244 × 56 com os 5 destinos + HAVOK 56 × 56.
/// Minimizada: círculo 56 × 56 com o ícone da aba ativa, ancorado à
/// esquerda; o HAVOK não se move. Com leitor de tela ativo, não minimiza.
class BldrNavBarV3 extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onChanged;
  final VoidCallback? onHavokTap;
  final BldrNavBarController? controller;

  const BldrNavBarV3({
    super.key,
    required this.selectedIndex,
    this.onChanged,
    this.onHavokTap,
    this.controller,
  });

  static const icons = [
    'assets/images/v2/icons/nav_home.svg',
    'assets/images/v2/icons/nav_barbell.svg',
    'assets/images/v2/icons/nav_users.svg',
    'assets/images/v2/icons/nav_tools_kitchen_2.svg',
    'assets/images/v2/icons/nav_user.svg',
  ];

  static const _mascot = 'assets/images/v2/havok_navbar.png';
  static const double _iconSize = 24;

  /// Largura da pílula expandida para a largura de tela [width]
  /// (NAVBAR_V2.md §7): 244 em 440, 220 em 320.
  static double pillWidthFor(double width) {
    final available = width -
        2 * BldrSpacingV2.navV3SideMargin -
        BldrSpacingV2.navV3Gap -
        BldrSpacingV2.navV3Havok;
    return math.min(BldrSpacingV2.navV3PillMax, math.max(available, 0));
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c == null) return _build(context, minimized: false);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => _build(context, minimized: c.minimized),
    );
  }

  Widget _build(BuildContext context, {required bool minimized}) {
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final isMin = minimized && !media.accessibleNavigation;
    final reduced = media.disableAnimations;
    final duration = reduced
        ? Duration.zero
        : Duration(milliseconds: isMin ? 300 : 280);
    final curve = isMin ? Curves.easeOutCubic : Curves.easeOutBack;

    final labels = [
      l10n.nav_tab_dashboard,
      l10n.nav_tab_workouts,
      l10n.nav_tab_community,
      l10n.nav_tab_nutrition,
      l10n.nav_tab_profile,
    ];
    final bottomGap =
        math.max(BldrSpacingV2.navBottom, media.viewPadding.bottom);
    final pillW = pillWidthFor(media.size.width);
    const h = BldrSpacingV2.navV3Height;
    final total = pillW + BldrSpacingV2.navV3Gap + BldrSpacingV2.navV3Havok;

    // Como bottomNavigationBar, a altura precisa ser finita. Minimizar só
    // muda a largura → o padding das telas é o mesmo nos dois estados.
    return SizedBox(
      height: bottomGap + h,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomGap),
          child: SizedBox(
            width: total,
            height: h,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: duration,
                  curve: curve,
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: isMin ? h : pillW,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const _NavGlass(radius: BldrRadiusV2.navV3),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(BldrRadiusV2.navV3),
                        child: AnimatedSwitcher(
                          duration: reduced
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          layoutBuilder: (current, previous) => Stack(
                            alignment: Alignment.centerLeft,
                            children: [...previous, if (current != null) current],
                          ),
                          child: isMin
                              ? _minimizedButton(l10n, labels)
                              : OverflowBox(
                                  key: const ValueKey('expanded'),
                                  alignment: Alignment.centerLeft,
                                  minWidth: pillW,
                                  maxWidth: pillW,
                                  child: Row(
                                    children: List.generate(
                                      icons.length,
                                      (i) => Expanded(
                                        child: _item(i, labels[i]),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: BldrSpacingV2.navV3Havok,
                  child: Semantics(
                    label: l10n.havok_entry_semantics,
                    button: true,
                    child: GestureDetector(
                      onTap: onHavokTap,
                      behavior: HitTestBehavior.opaque,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned.fill(
                            child: _NavGlass(radius: BldrRadiusV2.navV3),
                          ),
                          Image.asset(
                            _mascot,
                            width: BldrSpacingV2.navV3Mascot,
                            height: BldrSpacingV2.navV3Mascot,
                            filterQuality: FilterQuality.medium,
                            excludeFromSemantics: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _minimizedButton(AppLocalizations l10n, List<String> labels) {
    final i = selectedIndex.clamp(0, icons.length - 1);
    final hasActive = selectedIndex >= 0 && selectedIndex < icons.length;
    return Semantics(
      key: const ValueKey('minimized'),
      button: true,
      label: l10n.nav_minimized_semantics(hasActive ? labels[i] : ''),
      hint: l10n.nav_expand_hint,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: controller?.expand,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: BldrSpacingV2.navV3Height,
          height: BldrSpacingV2.navV3Height,
          child: Center(child: _icon(i, active: hasActive)),
        ),
      ),
    );
  }

  Widget _item(int index, String label) {
    final active = index == selectedIndex;
    return Semantics(
      label: label,
      selected: active,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged?.call(index),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: BldrSpacingV2.navV3Height,
          child: Center(child: _icon(index, active: active)),
        ),
      ),
    );
  }

  Widget _icon(int index, {required bool active}) {
    // Seleção = só a cor dourada (Q2), com transição de cor.
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(
        end: active ? BldrColorsV2.gold : BldrColorsV2.navIcon,
      ),
      duration: const Duration(milliseconds: 200),
      builder: (context, color, _) => SvgPicture.asset(
        icons[index],
        width: _iconSize,
        height: _iconSize,
        colorFilter: ColorFilter.mode(
          color ?? BldrColorsV2.navIcon,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

/// Material das cápsulas: vidro nativo do iOS 26 (`UIGlassEffect`) ou,
/// fora dele, fallback Flutter (blur + #101010 + brilho de borda).
///
/// O vidro nativo não aceita Opacity/clip acima dele — por isso ele fica
/// atrás e o conteúdo é irmão no Stack.
class _NavGlass extends StatelessWidget {
  final double radius;

  const _NavGlass({required this.radius});

  @override
  Widget build(BuildContext context) {
    if (LiquidGlassPlatform.supportsNativeGlass) {
      return LiquidGlassSurface(
        borderRadius: radius,
        style: const LiquidGlassStyle(
          nativeInterfaceStyle: LiquidGlassInterfaceStyle.dark,
        ),
      );
    }
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        // Frost 6 do Figma.
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [BldrColorsV2.navGlassSheen, BldrColorsV2.navGlassTint],
            ),
            border: Border.all(color: BldrColorsV2.navGlassEdge, width: 0.5),
            boxShadow: const [
              BoxShadow(color: BldrColorsV2.navGlassEdgeLow, blurRadius: 1),
            ],
          ),
        ),
      ),
    );
  }
}
