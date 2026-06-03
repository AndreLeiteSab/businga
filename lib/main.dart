import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/repositories/transit_repository.dart';
import 'services/bus_simulator.dart';

void main() {
  final repository = TransitRepository();

  runApp(
    ChangeNotifierProvider(
      create: (_) => BusSimulator(repository.getRoutes()),
      child: const BusIngaApp(),
    ),
  );
}
