import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/constants/app_assets.dart';
import 'package:tui_trip_planner/config/themes/style_guide.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/shared_widgets/tp_card.dart';

class TripPlannerHeader extends StatelessWidget {
  const TripPlannerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    return LayoutBuilder(
      builder: (context, constraints) {
        final artWidth = (constraints.maxWidth * 0.44)
            .clamp(132.0, 190.0)
            .toDouble();

        return ClipRRect(
          borderRadius: StyleGuide.cardRadius,
          child: TpCard(
            child: Stack(
              children: [
                if (Theme.of(context).brightness == Brightness.light)
                  Positioned.fill(
                    child: SvgPicture.asset(
                      AppAssets.headerSky,
                      fit: BoxFit.cover,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.asset(
                                AppAssets.tuiLogo,
                                width: 76,
                                height: 36,
                                fit: BoxFit.contain,
                                semanticLabel: l10n.logo,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.hubTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(l10n.appSubtitle, style: textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      if (!large)
                        SizedBox(
                          width: artWidth,
                          height: 112,
                          child: Semantics(
                            image: true,
                            label: l10n.airplane,
                            child: SvgPicture.asset(
                              AppAssets.routeLoading,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
