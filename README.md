# 🚌 BusIngá

**App de rastreamento de ônibus urbano de Maringá-PR.** MVP acadêmico desenvolvido para as disciplinas de **Gerência de Projetos** e **Arquitetura de Software** (UNICV), com foco em **UI/UX** e usabilidade acessível.

> Startup fictícia **BusIngá** — solução concorrente do app "Vou De Ônibus" (TCCC), priorizando uma experiência de uso mais simples para todos os públicos.

---

## 📖 Sobre

O BusIngá permite ao passageiro **consultar a localização e os horários** dos ônibus de Maringá em um mapa interativo. É um **MVP (Mínimo Produto Viável)**: totalmente navegável e funcional, porém com **dados mockados** — não há backend nem GPS real. A movimentação dos ônibus e a previsão de chegada são **simuladas no cliente**, de forma coerente e fácil de demonstrar.

## 👥 Equipe e cargos

| Cargo | Integrante |
|---|---|
| CTO (Chief Technology Officer) | Nicolas Ribeiro |
| PM (Project Manager) | Gabriel Freitas |
| Tech Lead | Lucas Ribeiro |
| DevOps Specialist | Felipe Pontillo |
| QA | Arielle Celin |
| UX Lead | André Leite |

## ✨ Funcionalidades

- 🗺️ **Mapa em tempo real (simulado)** — ônibus se movendo sobre o traçado real das ruas (OpenStreetMap), paradas e legenda de linhas.
- 🚍 **Linhas** — lista de todas as linhas com **busca/filtro** por código ou nome.
- ⭐ **Favoritos** — favorite linhas e paradas; ficam salvos localmente e aparecem no topo da lista.
- 🧭 **Detalhe da linha** — sequência de paradas em timeline + botão **"Ver no mapa"** que centraliza o trajeto.
- ⏱️ **Detalhe da parada** — **previsão de chegada** ("próximo em X min") e grade de horários.

## 🛠️ Stack e dependências

- **[Flutter](https://flutter.dev/)** (Dart) — app multiplataforma (Android/iOS).
- **[flutter_map](https://pub.dev/packages/flutter_map)** + **[latlong2](https://pub.dev/packages/latlong2)** — mapa via tiles do OpenStreetMap (gratuito, sem API key).
- **[provider](https://pub.dev/packages/provider)** — gerência de estado (posição dos ônibus, navegação, favoritos).
- **[shared_preferences](https://pub.dev/packages/shared_preferences)** — persistência local dos favoritos.
- **[intl](https://pub.dev/packages/intl)** — formatação de horários e cálculo de chegada.

## 📁 Estrutura do projeto

```
lib/
├── main.dart                 # Entry point + injeção de Providers
├── app.dart                  # MaterialApp, tema e casca de navegação (HomeShell)
├── core/                     # Tema, constantes (coords de Maringá), utilitários
├── models/                   # BusRoute, Bus, BusStop, Schedule
├── data/                     # Dados mockados + TransitRepository (fachada de acesso)
├── services/                 # BusSimulator, ArrivalService, Home/Favorites controllers
├── features/                 # Telas: map, routes, stops
└── widgets/                  # Componentes reutilizáveis (markers, tiles, cards)
```

> **Por que essa organização:** camadas `models` / `data` / `services` separadas deixam claro que tudo é mockado. O `TransitRepository` é uma **fachada** — trocar os mocks por uma API real no futuro significa reimplementar apenas essa classe, sem alterar as telas.

## 🚀 Como executar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.10.4`).

```bash
flutter pub get        # instala as dependências
flutter analyze        # verifica o código (esperado: zero erros)
flutter run            # roda em um emulador ou dispositivo
```

## 🏗️ Arquitetura (resumo do MVP)

```
Flutter UI (telas)
   └── Provider (estado)
         ├── BusSimulator      → move os ônibus (Timer + interpolação)
         ├── FavoritesController → favoritos (persistidos)
         └── HomeController    → aba ativa / "ver no mapa"
   └── TransitRepository (fachada)
         └── Dados mockados (rotas, paradas, horários)
   └── Tiles OpenStreetMap
```

**Evolução para produção:** o `TransitRepository` é o ponto de extensão para um backend real (API + banco + worker de previsão). O `BusSimulator` daria lugar a posições recebidas por WebSocket/SSE, e o `ArrivalService` a um cálculo de ETA no servidor — sem mudar a camada de UI.

## 📌 Status e limitações

- ✅ MVP funcional e navegável.
- ⚠️ **Dados mockados** — sem backend, GPS ou notificações push reais.
- 🎯 Foco do MVP: consulta de **localização e horários** dos ônibus com boa usabilidade.

---

*Projeto acadêmico — UNICV · Gerência de Projetos & Arquitetura de Software.*
