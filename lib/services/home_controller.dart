import 'package:flutter/foundation.dart';

import '../models/bus_route.dart';

/// Estado de navegação da casca principal (HomeShell).
///
/// Controla a aba ativa (Mapa | Linhas) e carrega o pedido de "ver uma
/// linha no mapa": o [MapScreen] consome a rota pendente e a enquadra.
class HomeController extends ChangeNotifier {
  int _currentTab = 0;
  int get currentTab => _currentTab;

  BusRoute? _routeToFocus;

  void goToTab(int index) {
    if (index == _currentTab) return;
    _currentTab = index;
    notifyListeners();
  }

  /// Pede para exibir [route] no mapa: troca para a aba do mapa e
  /// marca a rota a ser enquadrada (consumida uma única vez pelo MapScreen).
  void showRouteOnMap(BusRoute route) {
    _routeToFocus = route;
    _currentTab = 0;
    notifyListeners();
  }

  /// Retorna a rota pendente de enquadramento (uma só vez) e limpa o pedido.
  BusRoute? consumeRouteToFocus() {
    final route = _routeToFocus;
    _routeToFocus = null;
    return route;
  }
}
