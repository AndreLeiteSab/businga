import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/transit_repository.dart';
import '../../models/bus_route.dart';
import '../../services/favorites_controller.dart';
import '../../widgets/branded_app_bar.dart';
import '../../widgets/route_tile.dart';
import 'route_detail_screen.dart';

/// Lista de todas as linhas de ônibus, com busca e favoritos.
class RoutesListScreen extends StatefulWidget {
  const RoutesListScreen({super.key});

  @override
  State<RoutesListScreen> createState() => _RoutesListScreenState();
}

class _RoutesListScreenState extends State<RoutesListScreen> {
  final _repository = TransitRepository();
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesController>();
    final all = _repository.getRoutes();

    // Filtro por código ou nome (case-insensitive).
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? all
        : all
              .where(
                (r) =>
                    r.code.toLowerCase().contains(q) ||
                    r.name.toLowerCase().contains(q),
              )
              .toList();

    // Favoritos primeiro, preservando a ordem original dentro de cada grupo.
    final favs = <BusRoute>[];
    final others = <BusRoute>[];
    for (final r in filtered) {
      (favorites.isRouteFavorite(r.id) ? favs : others).add(r);
    }
    final ordered = [...favs, ...others];

    return Scaffold(
      appBar: const BrandedAppBar(
        title: 'Linhas',
        subtitle: 'Toque para ver paradas e horários',
        showLogo: true,
      ),
      body: Column(
        children: [
          _SearchField(
            controller: _searchController,
            query: _query,
            onChanged: (v) => setState(() => _query = v),
            onClear: () {
              _searchController.clear();
              setState(() => _query = '');
            },
          ),
          Expanded(
            child: ordered.isEmpty
                ? _EmptyResults(query: _query)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.route_rounded,
                            color: AppColors.teal,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            q.isEmpty
                                ? '${ordered.length} linhas ativas'
                                : '${ordered.length} resultado(s)',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      for (final route in ordered)
                        RouteTile(
                          route: route,
                          isFavorite: favorites.isRouteFavorite(route.id),
                          onToggleFavorite: () =>
                              favorites.toggleRoute(route.id),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RouteDetailScreen(route: route),
                            ),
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

/// Campo de busca de linhas no topo da lista.
class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar linha (ex.: L-100 ou Shopping)',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Limpar',
                  onPressed: onClear,
                ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
          ),
        ),
      ),
    );
  }
}

/// Estado vazio quando a busca não encontra nenhuma linha.
class _EmptyResults extends StatelessWidget {
  final String query;
  const _EmptyResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              'Nenhuma linha encontrada para "$query".',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
