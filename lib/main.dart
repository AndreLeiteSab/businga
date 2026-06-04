import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/repositories/transit_repository.dart';
import 'services/bus_simulator.dart';
import 'services/favorites_controller.dart';
import 'services/home_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = TransitRepository();
  final favorites = FavoritesController();
  await favorites.load(); // carrega favoritos persistidos antes do 1º frame

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BusSimulator(repository.getRoutes()),
        ),
        ChangeNotifierProvider(create: (_) => HomeController()),
        ChangeNotifierProvider.value(value: favorites),
      ],
      child: const BusIngaApp(),
    ),
  );
}
