import 'package:material_ui/material_ui.dart';

import '../models/dental_service.dart';

/// A service's icon on a soft tile in its category color.
class ServiceIcon extends StatelessWidget {
  const ServiceIcon({
    super.key,
    required this.service,
    this.size = 56,
    this.hero = false,
  });

  final DentalService service;
  final double size;
  final bool hero;

  static Object heroTag(DentalService service) => 'service-${service.id}';

  @override
  Widget build(BuildContext context) {
    final color = service.category.color;
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(service.icon, color: color, size: size * 0.5),
    );
    return hero ? Hero(tag: heroTag(service), child: tile) : tile;
  }
}
