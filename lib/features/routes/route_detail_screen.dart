import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/transit_repository.dart';
import '../../models/bus_route.dart';
import '../../services/favorites_controller.dart';
import '../../services/home_controller.dart';
import '../../widgets/branded_app_bar.dart';
import '../../widgets/route_badge.dart';
import '../stops/stop_detail_screen.dart';

/// Detalhe de uma linha: sequência de paradas do trajeto no estilo timeline.
class RouteDetailScreen extends StatelessWidget {
  final BusRoute route;

  RouteDetailScreen({super.key, required this.route});

  final _repository = TransitRepository();

  @override
  Widget build(BuildContext context) {
    final stops = _repository.stopsOfRoute(route.id);

    return Scaffold(
      appBar: BrandedAppBar(
        title: route.name,
        subtitle: route.code,
        actions: [
          Consumer<FavoritesController>(
            builder: (context, favorites, _) {
              final fav = favorites.isRouteFavorite(route.id);
              return IconButton(
                icon: Icon(
                  fav ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: fav ? AppColors.sun : Colors.white,
                ),
                tooltip: fav ? 'Remover dos favoritos' : 'Favoritar linha',
                onPressed: () => favorites.toggleRoute(route.id),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _RouteHeader(route: route, stopCount: stops.length),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                context.read<HomeController>().showRouteOnMap(route);
                // Fecha as telas de detalhe e volta à casca (aba do mapa).
                Navigator.popUntil(context, (r) => r.isFirst);
              },
              icon: const Icon(Icons.map_rounded),
              label: const Text('Ver no mapa'),
              style: FilledButton.styleFrom(
                backgroundColor: route.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  for (var i = 0; i < stops.length; i++)
                    _TimelineStop(
                      label: stops[i].name,
                      color: route.color,
                      isFirst: i == 0,
                      isLast: i == stops.length - 1,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StopDetailScreen(stop: stops[i]),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteHeader extends StatelessWidget {
  final BusRoute route;
  final int stopCount;

  const _RouteHeader({required this.route, required this.stopCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: route.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: route.color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          RouteBadge(code: route.code, color: route.color, fontSize: 14),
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
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$stopCount paradas no trajeto',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Item da timeline: bolinha + linha vertical + nome da parada.
class _TimelineStop extends StatelessWidget {
  final String label;
  final Color color;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  const _TimelineStop({
    required this.label,
    required this.color,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          children: [
            const SizedBox(width: 20),
            // Coluna da timeline (linha + bolinha)
            SizedBox(
              width: 24,
              child: Column(
                children: [
                  Container(
                    width: 2,
                    height: 14,
                    color: isFirst ? Colors.transparent : color,
                  ),
                  _TimelineDot(color: color, big: isFirst || isLast),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isLast ? Colors.transparent : color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isFirst || isLast)
                            Text(
                              isFirst ? 'Origem' : 'Destino',
                              style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          Text(
                            label,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.muted,
                      size: 20,
                    ),
                    const SizedBox(width: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineDot extends StatelessWidget {
  final Color color;
  final bool big;

  const _TimelineDot({required this.color, required this.big});

  @override
  Widget build(BuildContext context) {
    final size = big ? 16.0 : 12.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: big ? color : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: big ? 0 : 3),
        boxShadow: big
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
    );
  }
}
