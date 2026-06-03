/// Horário previsto de passagem de uma linha por uma parada.
class Schedule {
  final String routeId;
  final String stopId;

  /// Horários de partida ao longo do dia, no formato "HH:mm".
  final List<String> departures;

  const Schedule({
    required this.routeId,
    required this.stopId,
    required this.departures,
  });
}
