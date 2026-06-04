import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants/maringa_coords.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/transit_repository.dart';
import '../../services/bus_simulator.dart';
import '../../services/home_controller.dart';
import '../../widgets/branded_app_bar.dart';
import '../../widgets/bus_marker.dart';
import '../../widgets/stop_marker.dart';
import '../stops/stop_detail_screen.dart';

/// Mapa de Maringá com paradas e ônibus se movendo em tempo real (mock).
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapController = MapController();
  final _repository = TransitRepository();
  HomeController? _home;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BusSimulator>().start();
      _home = context.read<HomeController>()..addListener(_onHomeChanged);
      _maybeFocusRoute(); // caso a rota tenha sido pedida antes do mapa montar
    });
  }

  void _onHomeChanged() => _maybeFocusRoute();

  /// Se houver uma linha pendente (via "Ver no mapa"), enquadra o trajeto.
  void _maybeFocusRoute() {
    final route = _home?.consumeRouteToFocus();
    if (route == null || route.path.isEmpty) return;
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: route.path,
        padding: const EdgeInsets.all(56),
        maxZoom: MaringaCoords.maxZoom,
      ),
    );
  }

  @override
  void dispose() {
    _home?.removeListener(_onHomeChanged);
    super.dispose();
  }

  /// Pede permissão (se preciso), obtém a posição real e move o mapa até ela.
  Future<void> _goToMyLocation() async {
    final messenger = ScaffoldMessenger.of(context);

    if (!await Geolocator.isLocationServiceEnabled()) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ative a localização do dispositivo.')),
      );
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Permissão de localização negada.')),
      );
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    _mapController.move(LatLng(pos.latitude, pos.longitude), 16);
  }

  @override
  Widget build(BuildContext context) {
    final routes = _repository.getRoutes();
    final stops = _repository.getStops();

    return Scaffold(
      appBar: const BrandedAppBar(
        title: 'BusIngá',
        subtitle: 'Acompanhe seu ônibus em tempo real',
        showLogo: true,
      ),
      floatingActionButton: Padding(
        // Empurra acima da legenda flutuante para não sobrepor.
        padding: const EdgeInsets.only(bottom: 64),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton.small(
              heroTag: 'fab-city',
              tooltip: 'Centralizar em Maringá',
              backgroundColor: Colors.white,
              foregroundColor: AppColors.navy,
              onPressed: () => _mapController.move(
                MaringaCoords.center,
                MaringaCoords.defaultZoom,
              ),
              child: const Icon(Icons.location_city_rounded),
            ),
            const SizedBox(height: 12),
            FloatingActionButton(
              heroTag: 'fab-me',
              tooltip: 'Minha localização',
              onPressed: _goToMyLocation,
              child: const Icon(Icons.my_location_rounded),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: MaringaCoords.center,
              initialZoom: MaringaCoords.defaultZoom,
              minZoom: MaringaCoords.minZoom,
              maxZoom: MaringaCoords.maxZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.businga.app',
              ),
              PolylineLayer(
                polylines: [
                  for (final route in routes)
                    Polyline(
                      points: route.path,
                      strokeWidth: 5,
                      color: route.color.withValues(alpha: 0.75),
                      borderStrokeWidth: 1.5,
                      borderColor: Colors.white,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (final stop in stops)
                    Marker(
                      point: stop.position,
                      width: 20,
                      height: 20,
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StopDetailScreen(stop: stop),
                          ),
                        ),
                        child: const StopMarker(),
                      ),
                    ),
                ],
              ),
              Consumer<BusSimulator>(
                builder: (context, sim, _) {
                  return MarkerLayer(
                    markers: [
                      for (final bus in sim.buses)
                        Marker(
                          point: bus.position,
                          width: 44,
                          height: 44,
                          child: BusMarker(
                            color: _repository.routeById(bus.routeId).color,
                            bearing: bus.bearing,
                          ),
                        ),
                    ],
                  );
                },
              ),
              // Bolinha azul com a localização real do usuário (GPS).
              CurrentLocationLayer(),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: _RoutesLegend(routes: routes),
          ),
        ],
      ),
    );
  }
}

/// Pequena legenda flutuante com as cores das linhas.
class _RoutesLegend extends StatelessWidget {
  final List routes;
  const _RoutesLegend({required this.routes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final r in routes)
            Row(
              children: [
                Container(
                  width: 14,
                  height: 4,
                  decoration: BoxDecoration(
                    color: r.color as Color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  r.code as String,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
