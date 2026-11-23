import 'package:material_ui/material_ui.dart';

class TpCard extends StatelessWidget {
  const TpCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderRadius,
    this.clipBehavior,
    this.elevation,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final BorderRadiusGeometry? borderRadius;
  final Clip? clipBehavior;
  final double? elevation;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius;
    final themeShape = CardTheme.of(context).shape;
    return Card(
      margin: margin,
      color: color,
      shape: radius == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: radius,
              side: themeShape is RoundedRectangleBorder
                  ? themeShape.side
                  : BorderSide.none,
            ),
      clipBehavior: clipBehavior,
      elevation: elevation,
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
  }
}
