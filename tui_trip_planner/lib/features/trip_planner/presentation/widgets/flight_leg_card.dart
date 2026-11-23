import 'package:material_ui/material_ui.dart';

import '../../../../config/themes/style_guide.dart';
import '../../domain/entities/flight_connection.dart';

class FlightLegCard extends StatelessWidget {
  const FlightLegCard({
    super.key,
    required this.index,
    required this.connection,
    required this.isLast,
  });

  final int index;
  final FlightConnection connection;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Semantics(
                label: 'Flight $index',
                child: const CircleAvatar(
                  radius: 17,
                  backgroundColor: StyleGuide.primaryContainerColor,
                  child: Icon(
                    Icons.flight_rounded,
                    size: 19,
                    color: StyleGuide.primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${connection.from} → ${connection.to}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text('${connection.price}', style: textTheme.labelSmall),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, indent: 44, color: StyleGuide.borderColor),
      ],
    );
  }
}
