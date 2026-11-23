import 'package:material_ui/material_ui.dart';

import '../config/themes/style_guide.dart';

class TpProgressIndicator extends StatelessWidget {
  const TpProgressIndicator({
    super.key,
    this.size = 160,
    this.semanticsLabel = 'Loading',
  });

  final double size;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: size < 24 ? 2.5 : 3.5,
            color: StyleGuide.primaryColor,
            backgroundColor: StyleGuide.primaryContainerColor,
          ),
        ),
      ),
    );
  }
}
