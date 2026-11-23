import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/shared_widgets/tp_card.dart';

import '../../../../config/constants/app_assets.dart';
import '../../../../config/constants/app_constants.dart';
import '../../../../config/themes/style_guide.dart';

class TripPlannerHeader extends StatelessWidget {
  const TripPlannerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
                                semanticLabel: 'TUI logo',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppConstants.hubTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.headlineSmall?.copyWith(
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppConstants.appSubtitle,
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: artWidth,
                        height: 112,
                        child: Semantics(
                          image: true,
                          label: 'Airplane flying through clouds',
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
