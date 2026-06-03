import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/bus_route.dart';
import '../services/arrival_service.dart';
import 'route_badge.dart';

/// Cartão com a previsão de chegada de uma linha em uma parada.
class ArrivalCard extends StatelessWidget {
  final BusRoute route;
  final ArrivalPrediction? prediction;

  const ArrivalCard({super.key, required this.route, required this.prediction});

  @override
  Widget build(BuildContext context) {
    final p = prediction;
    final isNow = p != null && p.minutesUntil == 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            RouteBadge(code: route.code, color: route.color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    route.name,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p == null
                        ? 'Sem mais horários hoje'
                        : 'Próximo às ${p.nextDeparture}',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _Eta(prediction: p, color: route.color, isNow: isNow),
          ],
        ),
      ),
    );
  }
}

class _Eta extends StatelessWidget {
  final ArrivalPrediction? prediction;
  final Color color;
  final bool isNow;

  const _Eta({required this.prediction, required this.color, required this.isNow});

  @override
  Widget build(BuildContext context) {
    if (prediction == null) {
      return const Text(
        '—',
        style: TextStyle(
          color: AppColors.muted,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            isNow ? 'agora' : '${prediction!.minutesUntil}',
            style: TextStyle(
              color: color,
              fontSize: isNow ? 14 : 20,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          if (!isNow) ...[
            const SizedBox(height: 2),
            Text(
              'min',
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
