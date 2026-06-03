import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Marcador de parada no mapa — pino branco com anel da marca.
class StopMarker extends StatelessWidget {
  const StopMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.navy, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.circle,
          size: 5,
          color: AppColors.teal,
        ),
      ),
    );
  }
}
