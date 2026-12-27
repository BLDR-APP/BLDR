import 'package:flutter/material.dart';

import 'package:bldr_fitness/design_system/bldr_nav_bar_v3.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Skeleton da Home exibido entre a splash e a Home pronta (Figma 44:200).
/// Placeholder constante e inerte (Redacted Loading v1.0): sem dado, sem
/// use case, toques bloqueados.
class BldrHomeSkeleton extends StatelessWidget {
  const BldrHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BldrSplashColorsV2.obsidian,
      child: IgnorePointer(
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: BldrRedacted(
                  loading: true,
                  revealDelay: Duration.zero,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      const Bone.circle(size: 42),
                      const SizedBox(width: 12),
                      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _Bar(144, 15, 7),
                        SizedBox(height: 7),
                        _Bar(104, 10, 5),
                      ]),
                      const Spacer(),
                      const Bone.circle(size: 38),
                    ]),
                    const SizedBox(height: 18),
                    const BldrOfficialDivider(),
                    const SizedBox(height: 18),
                    const _Card(
                      border: BldrSplashColorsV2.skeletonHeroBorder,
                      radius: 22,
                      padding: EdgeInsets.all(20),
                      gap: 14,
                      children: [
                        _Bar(108, 11, 5),
                        _Bar(224, 22, 8),
                        _Bar(172, 13, 6),
                        _Bar(double.infinity, 46, 23),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: _StatCard()),
                      SizedBox(width: 12),
                      Expanded(child: _StatCard()),
                    ]),
                    const SizedBox(height: 18),
                    const _Card(
                      padding: EdgeInsets.all(16),
                      horizontal: true,
                      children: [
                        Bone.circle(size: 36),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _Bar(120, 10, 5),
                            SizedBox(height: 8),
                            _Bar(double.infinity, 12, 6, trailing: 42),
                            SizedBox(height: 8),
                            _Bar(210, 12, 6),
                          ]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const _Card(
                      color: BldrSplashColorsV2.skeletonCardSoft,
                      border: BldrSplashColorsV2.skeletonBorderSoft,
                      padding: EdgeInsets.all(16),
                      gap: 14,
                      children: [
                        _Bar(140, 11, 5),
                        _Bar(double.infinity, 14, 6, trailing: 18),
                        _Bar(280, 14, 6),
                      ],
                    ),
                  ]),
                ),
              ),
            ),
            const BldrNavBarV3(selectedIndex: 0),
          ]),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard();

  @override
  Widget build(BuildContext context) => const _Card(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 18),
        radius: 20,
        gap: 12,
        children: [
          Bone.square(size: 30, uniRadius: 10),
          _Bar(84, 10, 5),
          _Bar(96, 22, 7),
          _Bar(double.infinity, 6, 3),
        ],
      );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.children,
    required this.padding,
    this.color = BldrSplashColorsV2.skeletonCard,
    this.border = BldrSplashColorsV2.skeletonBorder,
    this.radius = 20,
    this.gap = 0,
    this.horizontal = false,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final Color color;
  final Color border;
  final double radius;
  final double gap;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0 && gap > 0) SizedBox(height: gap),
        children[i],
      ],
    ];
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: horizontal
          ? Row(children: children)
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: spaced),
    );
  }
}

/// Barra com a largura do mockup, limitada ao espaço disponível (320 px).
class _Bar extends StatelessWidget {
  const _Bar(this.width, this.height, this.radius, {this.trailing = 0});
  final double width;
  final double height;
  final double radius;
  final double trailing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, c) => Bone(
          width: (width.isFinite ? width : c.maxWidth - trailing).clamp(0, c.maxWidth).toDouble(),
          height: height,
          uniRadius: radius,
        ),
      );
}
