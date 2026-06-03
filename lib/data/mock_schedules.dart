import '../models/schedule.dart';

/// Horários mockados por linha/parada.
const mockSchedules = <Schedule>[
  Schedule(
    routeId: 'r1',
    stopId: 's1',
    departures: ['06:00', '06:20', '06:40', '07:00', '07:20', '07:40', '08:00'],
  ),
  Schedule(
    routeId: 'r1',
    stopId: 's3',
    departures: ['06:25', '06:45', '07:05', '07:25', '07:45', '08:05'],
  ),
  Schedule(
    routeId: 'r2',
    stopId: 's2',
    departures: ['06:10', '06:50', '07:30', '08:10', '08:50'],
  ),
  Schedule(
    routeId: 'r2',
    stopId: 's5',
    departures: ['06:30', '07:10', '07:50', '08:30', '09:10'],
  ),
  Schedule(
    routeId: 'r3',
    stopId: 's4',
    departures: ['06:15', '06:55', '07:35', '08:15', '08:55'],
  ),
];
