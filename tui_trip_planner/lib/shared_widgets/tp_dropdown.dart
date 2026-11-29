import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/constants/app_assets.dart';

class TpDropdown<T> extends StatelessWidget {
  const TpDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.prefixIcon,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      isDense: MediaQuery.textScalerOf(context).scale(16) < 24,
      itemHeight: null,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      ),
      icon: SvgPicture.asset(
        AppAssets.chevronDown,
        width: 20,
        height: 20,
        excludeFromSemantics: true,
      ),
      iconSize: 20,
      items: items,
      onChanged: onChanged,
    );
  }
}
