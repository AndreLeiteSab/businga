import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/bus_route.dart';
import 'route_badge.dart';

/// Item de lista que representa uma linha de ônibus.
class RouteTile extends StatelessWidget {
  final BusRoute route;
  final VoidCallback onTap;
  final bool isFavorite;

  /// Se informado, exibe o botão de favoritar (estrela) antes do chevron.
  final VoidCallback? onToggleFavorite;

  const RouteTile({
    super.key,
    required this.route,
    required this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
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
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${route.stopIds.length} paradas',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (onToggleFavorite != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: isFavorite ? AppColors.sun : AppColors.muted,
                  ),
                  tooltip: isFavorite
                      ? 'Remover dos favoritos'
                      : 'Adicionar aos favoritos',
                  onPressed: onToggleFavorite,
                ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
