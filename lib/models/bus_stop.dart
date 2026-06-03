import 'package:latlong2/latlong.dart';

/// Parada de ônibus.
class BusStop {
  final String id;
  final String name;
  final LatLng position;

  const BusStop({
    required this.id,
    required this.name,
    required this.position,
  });
}
