import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda as linhas e paradas favoritadas pelo usuário e as persiste
/// localmente (shared_preferences), para sobreviverem ao fechar o app.
///
/// É um [ChangeNotifier]: a UI escuta e se redesenha ao favoritar/desfavoritar.
class FavoritesController extends ChangeNotifier {
  static const _kRoutes = 'fav_routes';
  static const _kStops = 'fav_stops';

  final Set<String> _routeIds = {};
  final Set<String> _stopIds = {};

  Set<String> get favoriteRouteIds => Set.unmodifiable(_routeIds);
  Set<String> get favoriteStopIds => Set.unmodifiable(_stopIds);

  bool isRouteFavorite(String id) => _routeIds.contains(id);
  bool isStopFavorite(String id) => _stopIds.contains(id);

  /// Carrega os favoritos salvos. Chamar uma vez no start do app.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _routeIds
      ..clear()
      ..addAll(prefs.getStringList(_kRoutes) ?? const []);
    _stopIds
      ..clear()
      ..addAll(prefs.getStringList(_kStops) ?? const []);
    notifyListeners();
  }

  Future<void> toggleRoute(String id) async {
    _toggle(_routeIds, id);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleStop(String id) async {
    _toggle(_stopIds, id);
    notifyListeners();
    await _persist();
  }

  void _toggle(Set<String> set, String id) {
    if (!set.remove(id)) set.add(id);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kRoutes, _routeIds.toList());
    await prefs.setStringList(_kStops, _stopIds.toList());
  }
}
