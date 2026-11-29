import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/shared_widgets/tp_progress_indicator.dart';

enum TpButtonVariant { filled, outlined, text }

class TpButton extends StatelessWidget {
  const TpButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TpButtonVariant.filled,
    this.icon,
    this.isLoading = false,
    this.loadingSemanticsLabel = 'Loading',
    this.fullWidth = false,
    this.style,
    this.maxLines,
  });

  final String label;
  final VoidCallback? onPressed;
  final TpButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final String loadingSemanticsLabel;
  final bool fullWidth;
  final ButtonStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final action = isLoading ? null : onPressed;
    final leading = isLoading
        ? TpProgressIndicator(size: 19, semanticsLabel: loadingSemanticsLabel)
        : icon;
    final text = Text(
      label,
      maxLines: maxLines,
      textAlign: maxLines == null ? null : TextAlign.center,
    );
    final button = switch (variant) {
      TpButtonVariant.filled => FilledButton.icon(
        onPressed: action,
        icon: leading,
        label: text,
        style: style,
      ),
      TpButtonVariant.outlined => OutlinedButton.icon(
        onPressed: action,
        icon: leading,
        label: text,
        style: style,
      ),
      TpButtonVariant.text => TextButton.icon(
        onPressed: action,
        icon: leading,
        label: text,
        style: style,
      ),
    };
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
