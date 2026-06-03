Vou montar o plano completo do MVP. Como o foco é simplicidade acadêmica, escolhi **layer-first com leve toque feature-first** (pastas por camada, dados mockados isolados) — é mais fácil de explicar na banca do que uma arquitetura limpa cheia de abstrações. Código e nomes em **inglês**; comentários e dados de domínio em PT-BR.

---

## 1. Estrutura de pastas

`businga/
├── lib/
│   ├── main.dart                      # Entry point + setup de rotas
│   ├── app.dart                       # MaterialApp, tema, navegação
│   │
│   ├── core/
│   │   ├── theme/
│   │   │   └── app_theme.dart         # Cores BusIngá, tipografia
│   │   ├── constants/
│   │   │   └── maringa_coords.dart    # Centro do mapa, bounds da cidade
│   │   └── utils/
│   │       └── lat_lng_interpolator.dart  # Interpolação p/ animação
│   │
│   ├── models/
│   │   ├── bus_route.dart             # Linha
│   │   ├── bus.dart                   # Ônibus
│   │   ├── bus_stop.dart              # Parada
│   │   └── schedule.dart              # Horário
│   │
│   ├── data/
│   │   ├── mock_routes.dart           # Linhas mockadas de Maringá
│   │   ├── mock_stops.dart            # Paradas mockadas
│   │   ├── mock_schedules.dart        # Horários mockados
│   │   └── repositories/
│   │       └── transit_repository.dart # Fachada de acesso aos mocks
│   │
│   ├── services/
│   │   └── bus_simulator.dart         # Timer + movimento simulado
│   │
│   ├── features/
│   │   ├── map/
│   │   │   └── map_screen.dart        # Mapa em tempo real
│   │   ├── routes/
│   │   │   ├── routes_list_screen.dart
│   │   │   └── route_detail_screen.dart
│   │   └── stops/
│   │       └── stop_detail_screen.dart # Previsão de chegada
│   │
│   └── widgets/
│       ├── bus_marker.dart            # Marcador de ônibus no mapa
│       ├── route_tile.dart
│       └── arrival_card.dart
│
├── assets/
│   └── icons/                         # Ícone de ônibus/parada
├── test/
│   ├── models/
│   └── services/
├── pubspec.yaml
├── .gitignore
├── CLAUDE.md
└── README.md`

**Por que essa estrutura:** `models` + `data` + `services` separados deixam claríssimo que tudo é mockado (importante para a banca entender que não há backend). `features/` agrupa as telas por tema sem o overhead de uma Clean Architecture com use cases/datasources, que seria over-engineering para 4 telas.

---

## 2. Modelos de dados (Dart)

### `lib/models/bus_stop.dart`

`import 'package:latlong2/latlong.dart';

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
}`

### `lib/models/schedule.dart`

`/// Horário previsto de passagem de uma linha por uma parada.
class Schedule {
  final String routeId;
  final String stopId;
  /// Horários de partida ao longo do dia (HH:mm).
  final List<String> departures;

  const Schedule({
    required this.routeId,
    required this.stopId,
    required this.departures,
  });
}`

### `lib/models/bus_route.dart`

`import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Linha de ônibus (route).
class BusRoute {
  final String id;
  final String code;        // Ex: "L-100"
  final String name;        // Ex: "Centro <> Zona 7"
  final Color color;        // Cor de exibição no mapa/lista
  final List<String> stopIds;
  /// Trajeto desenhado (polyline) — sequência de pontos.
  final List<LatLng> path;

  const BusRoute({
    required this.id,
    required this.code,
    required this.name,
    required this.color,
    required this.stopIds,
    required this.path,
  });
}`

### `lib/models/bus.dart`

`import 'package:latlong2/latlong.dart';

/// Ônibus em circulação. A posição é mutável (atualizada pelo simulador).
class Bus {
  final String id;
  final String routeId;
  final String plate;       // Ex: "AYW-1234"
  LatLng position;
  double bearing;           // Direção em graus (p/ girar o ícone)

  Bus({
    required this.id,
    required this.routeId,
    required this.plate,
    required this.position,
    this.bearing = 0,
  });
}`

### Dados mockados — `lib/core/constants/maringa_coords.dart`

`import 'package:latlong2/latlong.dart';

class MaringaCoords {
  /// Catedral de Maringá — centro aproximado da cidade.
  static const LatLng center = LatLng(-23.4253, -51.9386);
  static const double defaultZoom = 13.5;
}`

### `lib/data/mock_stops.dart`

`import 'package:latlong2/latlong.dart';
import '../models/bus_stop.dart';

/// Paradas reais aproximadas de Maringá (coordenadas plausíveis).
const mockStops = <BusStop>[
  BusStop(id: 's1', name: 'Terminal Urbano',        position: LatLng(-23.4209, -51.9331)),
  BusStop(id: 's2', name: 'Catedral',               position: LatLng(-23.4253, -51.9386)),
  BusStop(id: 's3', name: 'UEM - Portão Principal',  position: LatLng(-23.4050, -51.9400)),
  BusStop(id: 's4', name: 'Shopping Avenida Center', position: LatLng(-23.4280, -51.9180)),
  BusStop(id: 's5', name: 'Zona 7 - Praça',          position: LatLng(-23.4360, -51.9500)),
  BusStop(id: 's6', name: 'Hospital Universitário',  position: LatLng(-23.4090, -51.9290)),
];`

### `lib/data/mock_routes.dart`

`import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/bus_route.dart';

final mockRoutes = <BusRoute>[
  BusRoute(
    id: 'r1',
    code: 'L-100',
    name: 'Terminal ↔ UEM',
    color: Colors.blue,
    stopIds: ['s1', 's2', 's6', 's3'],
    path: const [
      LatLng(-23.4209, -51.9331), // Terminal
      LatLng(-23.4253, -51.9386), // Catedral
      LatLng(-23.4090, -51.9290), // HU
      LatLng(-23.4050, -51.9400), // UEM
    ],
  ),
  BusRoute(
    id: 'r2',
    code: 'L-200',
    name: 'Centro ↔ Zona 7',
    color: Colors.green,
    stopIds: ['s2', 's5'],
    path: const [
      LatLng(-23.4253, -51.9386), // Catedral
      LatLng(-23.4360, -51.9500), // Zona 7
    ],
  ),
  BusRoute(
    id: 'r3',
    code: 'L-300',
    name: 'Terminal ↔ Shopping',
    color: Colors.deepOrange,
    stopIds: ['s1', 's2', 's4'],
    path: const [
      LatLng(-23.4209, -51.9331),
      LatLng(-23.4253, -51.9386),
      LatLng(-23.4280, -51.9180),
    ],
  ),
];`

### `lib/data/mock_schedules.dart`

`import '../models/schedule.dart';

const mockSchedules = <Schedule>[
  Schedule(routeId: 'r1', stopId: 's1',
      departures: ['06:00', '06:20', '06:40', '07:00', '07:20', '07:40']),
  Schedule(routeId: 'r1', stopId: 's3',
      departures: ['06:25', '06:45', '07:05', '07:25']),
  Schedule(routeId: 'r2', stopId: 's2',
      departures: ['06:10', '06:50', '07:30', '08:10']),
  Schedule(routeId: 'r3', stopId: 's4',
      departures: ['06:15', '06:55', '07:35', '08:15']),
];`

### `lib/data/repositories/transit_repository.dart`

`import '../../models/bus_route.dart';
import '../../models/bus_stop.dart';
import '../../models/schedule.dart';
import '../mock_routes.dart';
import '../mock_stops.dart';
import '../mock_schedules.dart';

/// Fachada única de acesso aos dados mockados.
/// Trocar por uma API real no futuro = só reimplementar aqui.
class TransitRepository {
  List<BusRoute> getRoutes() => mockRoutes;
  List<BusStop> getStops() => mockStops;

  BusRoute routeById(String id) => mockRoutes.firstWhere((r) => r.id == id);
  BusStop stopById(String id) => mockStops.firstWhere((s) => s.id == id);

  List<BusStop> stopsOfRoute(String routeId) {
    final route = routeById(routeId);
    return route.stopIds.map(stopById).toList();
  }

  List<Schedule> schedulesForStop(String stopId) =>
      mockSchedules.where((s) => s.stopId == stopId).toList();
}`

---

## 3. Telas do MVP

| # | Tela | Descrição | Widgets-chave |
| --- | --- | --- | --- |
| 1 | **MapScreen** *(obrigatória)* | Mapa de Maringá com ônibus se movendo em tempo real e paradas marcadas. Tela inicial. | `FlutterMap`, `TileLayer` (OSM), `MarkerLayer` (ônibus + paradas), `PolylineLayer` (trajetos), `FloatingActionButton` (recentralizar) |
| 2 | **RoutesListScreen** | Lista de todas as linhas com código, nome e cor. | `ListView.builder`, `RouteTile` (`ListTile` com `CircleAvatar` colorido) |
| 3 | **RouteDetailScreen** | Detalhe de uma linha: sequência de paradas + botão "ver no mapa". | `ListView`, `Stepper` ou `Column` com `ListTile`, `Card` |
| 4 | **StopDetailScreen** | Detalhe de uma parada: horários da linha + **previsão de chegada** ("próximo em 4 min"). | `ArrivalCard`, `ListView`, `Chip` para horários |

Navegação principal via **`BottomNavigationBar`** (2 abas: Mapa | Linhas). As telas de detalhe abrem por `Navigator.push`.

---

## 4. Pacotes recomendados (`pubspec.yaml`)

`dependencies:
  flutter:
    sdk: flutter
  flutter_map: ^7.0.2        # Mapa OpenStreetMap, gratuito, SEM API key
  latlong2: ^0.9.1           # Tipo LatLng usado pelo flutter_map
  provider: ^6.1.2           # Estado simples (notifica posição dos ônibus)
  intl: ^0.19.0              # Formatação de horários/cálculo de tempo
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0      # Lint padrão p/ qualidade`

**Justificativas:**

- **flutter_map** — exatamente o que você pediu: usa tiles do OpenStreetMap, não exige chave de API nem cartão de crédito (diferente do `google_maps_flutter`). Ideal para entrega acadêmica.
- **latlong2** — dependência do flutter_map; também serve para nossos modelos.
- **provider** — gerência de estado mínima. O simulador notifica e o mapa redesenha. Mais leve que Bloc/Riverpod para um MVP.
- **intl** — calcular "faltam X min" comparando horário atual com o `departures`.

---

## 5. Simulação de movimento dos ônibus

Abordagem: um `BusSimulator` (ChangeNotifier) roda um `Timer.periodic`. Cada ônibus avança um passo ao longo da `path` da sua linha, interpolando entre o ponto atual e o próximo. A cada tick ele chama `notifyListeners()` e o mapa redesenha os marcadores.

### `lib/services/bus_simulator.dart`

`import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../models/bus.dart';
import '../models/bus_route.dart';

class BusSimulator extends ChangeNotifier {
  final List<BusRoute> routes;
  final List<Bus> buses = [];
  final Map<String, int> _segmentIndex = {}; // busId -> índice do segmento
  final Map<String, double> _progress = {};  // busId -> 0..1 dentro do segmento

  Timer? _timer;
  static const _stepPerTick = 0.04; // fração avançada por tick (~velocidade)

  BusSimulator(this.routes) {
    _spawnBuses();
  }

  void _spawnBuses() {
    for (final route in routes) {
      final bus = Bus(
        id: 'bus-${route.id}',
        routeId: route.id,
        plate: 'AYW-${1000 + routes.indexOf(route)}',
        position: route.path.first,
      );
      buses.add(bus);
      _segmentIndex[bus.id] = 0;
      _progress[bus.id] = 0;
    }
  }

  void start() {
    _timer ??= Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    for (final bus in buses) {
      final path = routes.firstWhere((r) => r.id == bus.routeId).path;
      int seg = _segmentIndex[bus.id]!;
      double t = _progress[bus.id]! + _stepPerTick;

      // Chegou ao fim do segmento -> avança para o próximo
      if (t >= 1.0) {
        t = 0;
        seg++;
        if (seg >= path.length - 1) seg = 0; // volta ao início (loop)
      }

      final from = path[seg];
      final to = path[seg + 1];
      bus.position = LatLng(
        from.latitude + (to.latitude - from.latitude) * t,
        from.longitude + (to.longitude - from.longitude) * t,
      );
      bus.bearing = const Distance().bearing(from, to);

      _segmentIndex[bus.id] = seg;
      _progress[bus.id] = t;
    }
    notifyListeners(); // mapa redesenha
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}`

No `MapScreen`, envolva com `ChangeNotifierProvider` e use `Consumer<BusSimulator>` para redesenhar a `MarkerLayer` a cada notificação. Chame `start()` no `initState`.

> **Dica para a previsão de chegada:** sem GPS real, calcule a previsão de forma simples a partir dos `departures` mockados — pegue o próximo horário ≥ agora e mostre a diferença em minutos com `intl`. Fica coerente e é fácil de defender na banca.
> 

---

## 6. Diagrama de navegação

`┌─────────────────────────────────────────────┐
│              App (BottomNavigationBar)        │
├──────────────────────┬───────────────────────┤
│   Aba 1: MapScreen    │   Aba 2: RoutesList    │
│   (tela inicial)      │                        │
└──────────┬───────────┴───────────┬───────────┘
           │                        │
   tap no marcador           tap em uma linha
   de parada                       │
           │                        ▼
           │              ┌──────────────────────┐
           │              │  RouteDetailScreen    │
           │              │  (paradas da linha)   │
           │              └──────────┬───────────┘
           │                         │ tap em parada
           ▼                         ▼
        ┌──────────────────────────────────┐
        │        StopDetailScreen           │
        │  (horários + previsão de chegada) │
        └──────────────────────────────────┘`

Fluxo: **Mapa** é a entrada. O usuário ou explora o mapa e toca numa parada → vai direto pra `StopDetailScreen`; ou abre a aba **Linhas** → escolhe a linha (`RouteDetailScreen`) → escolhe a parada (`StopDetailScreen`). Botão "ver no mapa" no detalhe da linha volta à aba Mapa centralizando no trajeto.

---

## 7. Diagrama de Gantt (cronograma de 5 semanas)

                       `S1        S2        S3        S4        S5
                    │─────────│─────────│─────────│─────────│─────────│
UX LEAD
  Wireframes        ███████
  Design system       ████████
  Protótipo telas              ██████
  Ajustes finos                                              ████

TECH LEAD
  Setup projeto     ████
  Modelos + mocks      ██████
  MapScreen + map               ████████
  Telas linhas/paradas                   ████████
  Simulador ônibus                        ██████
  Integração/ajustes                                ████████  ████

DEVOPS
  Repo + .gitignore  ███
  CI (lint/test)        █████
  Build Android/iOS                                 ██████
  APK de entrega                                              █████

QA
  Plano de testes        ████
  Testes de modelos                  █████
  Testes de UI/manual                       ████████  ████
  Regressão final                                            ██████`

| Semana | Marco (milestone) |
| --- | --- |
| **S1** | Projeto criado, repo + CI configurados, wireframes prontos, modelos de dados definidos |
| **S2** | Design system + mocks completos; testes de modelos passando |
| **S3** | MapScreen funcional com mapa OSM e paradas; protótipo de UI aprovado |
| **S4** | Simulador animando ônibus + telas de linhas/paradas + previsão de chegada |
| **S5** | Integração final, testes de regressão, build/APK de entrega, ajustes de UX |

**Caminho crítico:** Setup → Modelos/Mocks → MapScreen → Simulador. Tudo depende dos modelos (S1–S2), por isso eles vêm cedo. O simulador (S4) é a peça de maior risco técnico — reservei folga na S5 para ajustes.