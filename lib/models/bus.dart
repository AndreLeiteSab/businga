import 'package:latlong2/latlong.dart';

/// Ônibus em circulação.
///
/// A posição e a direção são mutáveis: o [BusSimulator] as atualiza a cada tick.
class Bus {
  final String id;
  final String routeId;
  final String plate; // Ex: "AYW-1234"
  LatLng position;
  double bearing; // Direção em graus (para girar o ícone)

  Bus({
    required this.id,
    required this.routeId,
    required this.plate,
    required this.position,
    this.bearing = 0,
  });
}
