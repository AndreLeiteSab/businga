import '../../models/bus_route.dart';
import '../../models/bus_stop.dart';
import '../../models/schedule.dart';
import '../mock_routes.dart';
import '../mock_stops.dart';
import '../mock_schedules.dart';

/// Fachada única de acesso aos dados mockados.
///
/// Se um dia houver API real, basta reimplementar estes métodos —
/// o resto do app não muda.
class TransitRepository {
  List<BusRoute> getRoutes() => mockRoutes;

  List<BusStop> getStops() => mockStops;

  BusRoute routeById(String id) => mockRoutes.firstWhere((r) => r.id == id);

  BusStop stopById(String id) => mockStops.firstWhere((s) => s.id == id);

  /// Paradas de uma linha, na ordem do trajeto.
  List<BusStop> stopsOfRoute(String routeId) {
    final route = routeById(routeId);
    return route.stopIds.map(stopById).toList();
  }

  /// Horários de uma parada (todas as linhas que passam por ela).
  List<Schedule> schedulesForStop(String stopId) {
    return mockSchedules.where((s) => s.stopId == stopId).toList();
  }

  /// Linhas que param em uma dada parada.
  List<BusRoute> routesForStop(String stopId) {
    return mockRoutes.where((r) => r.stopIds.contains(stopId)).toList();
  }
}
