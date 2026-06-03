import 'package:flutter/material.dart';

/// Pílula colorida com o código da linha (ex.: "L-100"). Usada como
/// identificador visual consistente em toda a UI.
class RouteBadge extends StatelessWidget {
  final String code;
  final Color color;
  final double fontSize;

  const RouteBadge({
    super.key,
    required this.code,
    required this.color,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        code,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
