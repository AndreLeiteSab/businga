import 'package:latlong2/latlong.dart';
import '../models/bus_stop.dart';

/// Paradas mockadas de Maringá - PR (coordenadas aproximadas/plausíveis).
const mockStops = <BusStop>[
  BusStop(id: 's1', name: 'Terminal Urbano', position: LatLng(-23.4209, -51.9331)),
  BusStop(id: 's2', name: 'Catedral', position: LatLng(-23.4253, -51.9386)),
  BusStop(id: 's3', name: 'UEM - Portão Principal', position: LatLng(-23.4050, -51.9400)),
  BusStop(id: 's4', name: 'Shopping Avenida Center', position: LatLng(-23.4280, -51.9180)),
  BusStop(id: 's5', name: 'Zona 7 - Praça', position: LatLng(-23.4360, -51.9500)),
  BusStop(id: 's6', name: 'Hospital Universitário', position: LatLng(-23.4090, -51.9290)),
];
