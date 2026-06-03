import 'package:latlong2/latlong.dart';

/// Utilitários para interpolar coordenadas — base da animação dos ônibus.
class LatLngInterpolator {
  /// Interpola linearmente entre [from] e [to] com fração [t] (0..1).
  static LatLng lerp(LatLng from, LatLng to, double t) {
    return LatLng(
      from.latitude + (to.latitude - from.latitude) * t,
      from.longitude + (to.longitude - from.longitude) * t,
    );
  }

  /// Direção (bearing, em graus) de [from] para [to], para girar o ícone.
  static double bearing(LatLng from, LatLng to) {
    return const Distance().bearing(from, to);
  }
}
