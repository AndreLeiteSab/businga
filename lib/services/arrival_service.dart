import '../models/schedule.dart';

/// Resultado de previsão de chegada de uma linha em uma parada.
class ArrivalPrediction {
  final String routeId;
  final String nextDeparture; // "HH:mm"
  final int minutesUntil; // minutos até a próxima passagem

  const ArrivalPrediction({
    required this.routeId,
    required this.nextDeparture,
    required this.minutesUntil,
  });
}

/// Calcula a previsão de chegada a partir dos horários mockados.
///
/// Sem GPS real: pega o próximo horário >= agora e devolve a diferença
/// em minutos. É simples e coerente para a defesa acadêmica.
class ArrivalService {
  /// [now] é injetável para facilitar os testes.
  ArrivalPrediction? nextArrival(Schedule schedule, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final nowMinutes = current.hour * 60 + current.minute;

    for (final dep in schedule.departures) {
      final parts = dep.split(':');
      final depMinutes = int.parse(parts[0]) * 60 + int.parse(parts[1]);
      if (depMinutes >= nowMinutes) {
        return ArrivalPrediction(
          routeId: schedule.routeId,
          nextDeparture: dep,
          minutesUntil: depMinutes - nowMinutes,
        );
      }
    }
    return null; // sem mais horários hoje
  }
}
