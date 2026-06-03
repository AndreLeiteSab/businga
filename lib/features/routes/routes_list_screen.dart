import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/transit_repository.dart';
import '../../widgets/branded_app_bar.dart';
import '../../widgets/route_tile.dart';
import 'route_detail_screen.dart';

/// Lista de todas as linhas de ônibus disponíveis.
class RoutesListScreen extends StatelessWidget {
  RoutesListScreen({super.key});

  final _repository = TransitRepository();

  @override
  Widget build(BuildContext context) {
    final routes = _repository.getRoutes();

    return Scaffold(
      appBar: const BrandedAppBar(
        title: 'Linhas',
        subtitle: 'Toque para ver paradas e horários',
        showLogo: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            children: [
              const Icon(Icons.route_rounded, color: AppColors.teal, size: 18),
              const SizedBox(width: 6),
              Text(
                '${routes.length} linhas ativas',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final route in routes)
            RouteTile(
              route: route,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RouteDetailScreen(route: route),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
