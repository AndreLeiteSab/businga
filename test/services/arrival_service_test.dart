import 'package:flutter_test/flutter_test.dart';
import 'package:businga/models/schedule.dart';
import 'package:businga/services/arrival_service.dart';

void main() {
  final service = ArrivalService();

  const schedule = Schedule(
    routeId: 'r1',
    stopId: 's1',
    departures: ['06:00', '06:30', '07:00'],
  );

  test('retorna o próximo horário e os minutos restantes', () {
    final now = DateTime(2026, 5, 21, 6, 15);
    final result = service.nextArrival(schedule, now: now);

    expect(result, isNotNull);
    expect(result!.nextDeparture, '06:30');
    expect(result.minutesUntil, 15);
  });

  test('considera o horário exato como chegada "agora" (0 min)', () {
    final now = DateTime(2026, 5, 21, 7, 0);
    final result = service.nextArrival(schedule, now: now);

    expect(result!.nextDeparture, '07:00');
    expect(result.minutesUntil, 0);
  });

  test('retorna null quando não há mais horários no dia', () {
    final now = DateTime(2026, 5, 21, 8, 0);
    final result = service.nextArrival(schedule, now: now);

    expect(result, isNull);
  });
}
