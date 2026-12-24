import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';

/// Variante LOCAL do Divider oficial do BLDR (BLDR OFFICIAL COMPONENTS,
/// node 27:31), que ainda não existe no Flutter. Mesmo gradiente, opacidade,
/// espessura e pontas; só a largura se adapta ao espaço disponível.
class WlibDivider extends StatelessWidget {
  const WlibDivider({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 1,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(0.5)),
            gradient: LinearGradient(
              colors: [
                WlibColors.dividerEdge,
                WlibColors.dividerCenter,
                WlibColors.dividerEdge,
              ],
              stops: [0, 0.49, 1],
            ),
          ),
        ),
      );
}
