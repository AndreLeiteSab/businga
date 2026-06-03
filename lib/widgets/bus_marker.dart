import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Marcador de ônibus em movimento no mapa.
///
/// Halo translúcido + círculo sólido + ícone, rotacionado conforme a direção.
class BusMarker extends StatelessWidget {
  final Color color;
  final double bearing; // graus

  const BusMarker({super.key, required this.color, this.bearing = 0});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Halo (pulso visual)
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
        ),
        // Corpo do marcador, girado conforme a direção
        Transform.rotate(
          angle: bearing * math.pi / 180,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
      ],
    );
  }
}
