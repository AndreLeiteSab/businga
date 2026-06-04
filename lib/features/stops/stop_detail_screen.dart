import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/transit_repository.dart';
import '../../models/bus_route.dart';
import '../../models/bus_stop.dart';
import '../../models/schedule.dart';
import '../../services/arrival_service.dart';
import '../../services/favorites_controller.dart';
import '../../widgets/arrival_card.dart';
import '../../widgets/branded_app_bar.dart';
import '../../widgets/route_badge.dart';

/// Detalhe de uma parada: previsão de chegada e grade de horários.
class StopDetailScreen extends StatelessWidget {
  final BusStop stop;

  StopDetailScreen({super.key, required this.stop});

  final _repository = TransitRepository();
  final _arrivalService = ArrivalService();

  @override
  Widget build(BuildContext context) {
    final schedules = _repository.schedulesForStop(stop.id);

    return Scaffold(
      appBar: BrandedAppBar(
        title: stop.name,
        subtitle: 'Parada',
        actions: [
          Consumer<FavoritesController>(
            builder: (context, favorites, _) {
              final fav = favorites.isStopFavorite(stop.id);
              return IconButton(
                icon: Icon(
                  fav ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: fav ? AppColors.sun : Colors.white,
                ),
                tooltip: fav ? 'Remover dos favoritos' : 'Favoritar parada',
                onPressed: () => favorites.toggleStop(stop.id),
              );
            },
          ),
        ],
      ),
      body: schedules.isEmpty
          ? const _EmptyState()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _SectionTitle(
                  icon: Icons.schedule_rounded,
                  label: 'Próximas chegadas',
                ),
                const SizedBox(height: 8),
                for (final schedule in schedules)
                  ArrivalCard(
                    route: _repository.routeById(schedule.routeId),
                    prediction: _arrivalService.nextArrival(schedule),
                  ),
                const SizedBox(height: 24),
                _SectionTitle(
                  icon: Icons.event_note_rounded,
                  label: 'Grade de horários',
                ),
                const SizedBox(height: 8),
                for (final schedule in schedules)
                  _ScheduleCard(
                    route: _repository.routeById(schedule.routeId),
                    schedule: schedule,
                  ),
              ],
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.teal),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final BusRoute route;
  final Schedule schedule;

  const _ScheduleCard({required this.route, required this.schedule});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RouteBadge(code: route.code, color: route.color, fontSize: 12),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    route.name,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final dep in schedule.departures)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: route.color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: route.color.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      dep,
                      style: TextStyle(
                        color: route.color,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline_rounded, size: 48, color: AppColors.muted),
            SizedBox(height: 12),
            Text(
              'Nenhuma linha cadastrada nesta parada.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
