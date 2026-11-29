import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/constants/app_assets.dart';

enum StateIllustrationKind { routeLoading, noRoute, networkError, emptyCities }

class StateIllustration extends StatelessWidget {
  const StateIllustration({
    super.key,
    required this.kind,
    required this.semanticsLabel,
  });

  final StateIllustrationKind kind;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final asset = switch (kind) {
      StateIllustrationKind.routeLoading => AppAssets.routeLoading,
      StateIllustrationKind.noRoute => AppAssets.noRoute,
      StateIllustrationKind.networkError => AppAssets.networkError,
      StateIllustrationKind.emptyCities => AppAssets.emptyCities,
    };

    return Semantics(
      image: true,
      label: semanticsLabel,
      child: SvgPicture.asset(
        asset,
        width: 220,
        height: 140,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}
