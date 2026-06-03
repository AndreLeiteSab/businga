import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Linha de ônibus (route).
class BusRoute {
  final String id;
  final String code; // Ex: "L-100"
  final String name; // Ex: "Terminal ↔ UEM"
  final Color color; // Cor de exibição no mapa/lista
  final List<String> stopIds;

  /// Trajeto desenhado (polyline) — sequência de pontos.
  final List<LatLng> path;

  const BusRoute({
    required this.id,
    required this.code,
    required this.name,
    required this.color,
    required this.stopIds,
    required this.path,
  });
}
