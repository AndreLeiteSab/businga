import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../core/utils/lat_lng_interpolator.dart';
import '../models/bus.dart';
import '../models/bus_route.dart';

/// Simula o movimento dos ônibus ao longo do trajeto de cada linha.
///
/// O [BusRoute.path] traz o traçado real das ruas (muitos pontos curtos).
/// A cada tick o ônibus avança uma distância fixa em metros, consumindo
/// quantos pontos forem necessários — assim a velocidade é constante e
/// realista, independente da densidade da polyline. Ao chegar ao fim do
/// trajeto, recomeça (loop).
class BusSimulator extends ChangeNotifier {
  final List<BusRoute> routes;
  final List<Bus> buses = [];

  final Map<String, int> _segmentIndex = {}; // busId -> índice do segmento
  final Map<String, double> _progress = {}; // busId -> fração 0..1 no segmento

  static const Distance _distance = Distance();
  Timer? _timer;

  /// Distância (em metros) percorrida por tick — controla a velocidade.
  /// ~40 m por tick * 2 ticks/s = 80 m/s: ritmo agradável para a demo.
  static const double _metersPerTick = 40;
  static const Duration _tickInterval = Duration(milliseconds: 500);

  BusSimulator(this.routes) {
    _spawnBuses();
  }

  void _spawnBuses() {
    for (var i = 0; i < routes.length; i++) {
      final route = routes[i];
      if (route.path.isEmpty) continue;

      final bus = Bus(
        id: 'bus-${route.id}',
        routeId: route.id,
        plate: 'AYW-${1000 + i}',
        position: route.path.first,
      );
      buses.add(bus);
      _segmentIndex[bus.id] = 0;
      _progress[bus.id] = 0;
    }
  }

  /// Inicia o loop de animação (idempotente).
  void start() {
    _timer ??= Timer.periodic(_tickInterval, (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    for (final bus in buses) {
      final path = routes.firstWhere((r) => r.id == bus.routeId).path;
      if (path.length < 2) continue;

      var seg = _segmentIndex[bus.id]!;
      var t = _progress[bus.id]!;
      var budget = _metersPerTick; // metros a percorrer neste tick

      // Consome o orçamento de distância ao longo de quantos segmentos
      // forem necessários (segmentos curtos são atravessados de uma vez).
      // O contador evita loop infinito se a polyline for degenerada.
      var guard = 0;
      while (budget > 0 && guard++ < path.length) {
        final from = path[seg];
        final to = path[seg + 1];
        final segMeters = _distance(from, to);

        // Segmento degenerado (pontos coincidentes): pula para o próximo.
        if (segMeters < 0.01) {
          t = 0;
          seg = _nextSegment(seg, path.length);
          continue;
        }

        final remainingMeters = segMeters * (1 - t);
        if (budget < remainingMeters) {
          // Para dentro deste segmento.
          t += budget / segMeters;
          budget = 0;
        } else {
          // Ultrapassa o fim do segmento; sobra distância para o próximo.
          budget -= remainingMeters;
          t = 0;
          seg = _nextSegment(seg, path.length);
        }
      }

      final from = path[seg];
      final to = path[seg + 1];
      bus.position = LatLngInterpolator.lerp(from, to, t);
      bus.bearing = LatLngInterpolator.bearing(from, to);

      _segmentIndex[bus.id] = seg;
      _progress[bus.id] = t;
    }
    notifyListeners();
  }

  /// Próximo índice de segmento, voltando ao início ao terminar (loop).
  int _nextSegment(int seg, int pathLength) {
    final next = seg + 1;
    return next >= pathLength - 1 ? 0 : next;
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
