# Graph Report - box-game  (2026-11-28)

## Corpus Check
- 58 files · ~105,645 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 3 file(s) not represented in the graph (top: (none) 3)

## Summary
- 345 nodes · 463 edges · 32 communities (19 shown, 9 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 24 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `8db75090`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- PlayerDataService.lua
- check-data.cjs
- Training.client.lua
- TrainingService.lua
- Estado actual del proyecto
- TreadmillService.lua
- find-plugin-asset.py
- StatsHUD.client.lua
- Boxer.client.lua
- BoxerCombat.lua
- BoxerRig.lua
- prepare-animation-editor.lua
- Diseño del juego: box-game
- Bitácora
- Boxeador: comparación del estilo definitivo
- Decisiones
- BagService.lua
- CombatService.lua
- Prueba manual — Fase 3: gym jugable (parte A aprobada, parte B en curso)
- Subir las trece animaciones del boxeador
- Prueba manual — Fase 2 provisional y KeyframeSequence
- Prueba de Fase 1 — cerrada el 2026-11-26
- Guía histórica — gym anterior (2026-11-26)
- CLAUDE.md
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_stats_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_theme_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_gymservice_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_trainingservice_lua

## God Nodes (most connected - your core abstractions)
1. `Bitácora` - 26 edges
2. `Decisiones` - 21 edges
3. `Diseño del juego: box-game` - 15 edges
4. `Estado actual del proyecto` - 13 edges
5. `Reglas del proyecto (para cualquier IA: Claude Code, Codex, etc.)` - 11 edges
6. `Prueba manual — Fase 3: gym jugable (parte A aprobada, parte B en curso)` - 10 edges
7. `Combat.Start()` - 8 edges
8. `save()` - 8 edges
9. `load()` - 8 edges
10. `Training.Start()` - 8 edges

## Surprising Connections (you probably didn't know these)
- `Combat.Punch()` --calls--> `task.spawn()`  [INFERRED]
  src/ServerScriptService/Services/CombatService.lua → tools/check-training.lua
- `Service.Start()` --calls--> `task.spawn()`  [INFERRED]
  src/ServerScriptService/Services/PlayerDataService.lua → tools/check-training.lua
- `Training.Start()` --calls--> `task.spawn()`  [INFERRED]
  src/ServerScriptService/Services/TrainingService.lua → tools/check-training.lua
- `Training.Start()` --calls--> `task.wait()`  [INFERRED]
  src/ServerScriptService/Services/TrainingService.lua → tools/check-training.lua
- `scan()` --calls--> `task.spawn()`  [INFERRED]
  src/StarterPlayer/StarterPlayerScripts/Treadmill.client.lua → tools/check-training.lua

## Import Cycles
- None detected.

## Communities (32 total, 9 thin omitted)

### Community 0 - "PlayerDataService.lua"
Cohesion: 0.13
Nodes (20): game_getservice, script_parent_playerdataschema, Appearance.Validate(), Schema.New(), Schema.Validate(), validNumber(), finish(), load() (+12 more)

### Community 1 - "check-data.cjs"
Cohesion: 0.20
Nodes (9): ref_fs, ref_path, files, fs, L, { lua, lauxlib, lualib, to_luastring, to_jsstring }, path, root (+1 more)

### Community 2 - "Training.client.lua"
Cohesion: 0.07
Nodes (15): replicatedstorage_config_waitforchild, replicatedstorage_waitforchild, Rig.AssemblePreview(), updatePreview(), menuOpen(), step(), held(), hudVisible() (+7 more)

### Community 3 - "TrainingService.lua"
Cohesion: 0.36
Nodes (10): Boxer.Start(), allCapped(), near(), notify(), release(), Training.Begin(), Training.Cancel(), Training.Complete() (+2 more)

### Community 4 - "Estado actual del proyecto"
Cohesion: 0.06
Nodes (28): Al EMPEZAR cualquier sesión (en este orden), Al TERMINAR (obligatorio, aunque la sesión sea corta), Commits, Criterio de "terminado" por fase, Durante el trabajo, Estructura de carpetas, Lugar de pruebas en Studio (regla obligatoria), Regla de pruebas (+20 more)

### Community 5 - "TreadmillService.lua"
Cohesion: 0.36
Nodes (13): finish(), landingCFrame(), notify(), pickNext(), reward(), setSegment(), standCFrame(), step() (+5 more)

### Community 6 - "find-plugin-asset.py"
Cohesion: 0.33
Nodes (4): os, pathlib, struct, Read-only search of compressed Roblox plugin models; never imports them into…

### Community 8 - "Boxer.client.lua"
Cohesion: 0.21
Nodes (13): burst(), canAct(), getControls(), impact(), minigameOpen(), playAt(), popup(), received() (+5 more)

### Community 12 - "BoxerCombat.lua"
Cohesion: 0.16
Nodes (9): script_parent_boxerkeyframes, script_parent_config_boxer, Animations.Bind(), asset(), Combat.PunchDuration(), Combat.SpeedFactor(), Sequences.Build(), Sequences.Export() (+1 more)

### Community 13 - "BoxerRig.lua"
Cohesion: 0.28
Nodes (7): key(), Rig.Create(), Rig.Description(), Rig.Dress(), Rig.Gloves(), Rig.Scale(), Physique.Resolve()

### Community 16 - "Diseño del juego: box-game"
Cohesion: 0.08
Nodes (24): 10. Estilo visual, 11. Alcance de la v1, 12. Monetización, 13. Preguntas abiertas, 1. Idea en una frase, 2. Jugador y por qué vuelve, 3. Mecánica central, 4. Bucle de juego (+16 more)

### Community 17 - "Bitácora"
Cohesion: 0.07
Nodes (26): 2026-11-26 16:10 · [claude] · Estructura inicial, 2026-11-26 16:30 · [claude] · Diseño, 2026-11-26 16:36 · [claude] · Diseño, 2026-11-26 16:43 · [codex] · Fase 1, 2026-11-26 16:53 · [codex] · Fase 1, 2026-11-26 17:00 · [codex] · Fase 1, 2026-11-26 17:05 · [codex] · Fase 1, 2026-11-26 17:12 · [codex] · Fase 1 (+18 more)

### Community 18 - "Boxeador: comparación del estilo definitivo"
Cohesion: 0.10
Nodes (18): A — Glenn, B — Athletic Muscle Man, C — Athletic Muscle Body (adidas), Cuatro opciones probadas, D — Superhero, Fase 2 — Parte A: elegir cuerpo, Propuesta de progresión, aún sin aprobar, Receta y observaciones técnicas (+10 more)

### Community 19 - "Decisiones"
Cohesion: 0.09
Nodes (21): 2026-11-26 · [claude] · Commits directos a main, 2026-11-26 · [claude] · Diseño del juego, 2026-11-26 · [claude] · Estructura del repo, 2026-11-26 · [claude] · Fase 1: HUD y pruebas desde MCP, 2026-11-26 · [claude] · Modo práctica y ForgeGUI, 2026-11-26 · [codex] · Datos y stats de Fase 1, 2026-11-26 · [codex] · Espera por candado de otra sesión, 2026-11-26 · [codex] · Fase 1 cerrada y gym de Fase 2 (+13 more)

### Community 20 - "BagService.lua"
Cohesion: 0.36
Nodes (5): Bag.Start(), impact(), notify(), reward(), setupPhysics()

### Community 21 - "CombatService.lua"
Cohesion: 0.41
Nodes (13): Combat.Block(), Combat.Dodge(), Combat.IsTired(), Combat.Punch(), Combat.ReceiveHit(), Combat.SetEnergy(), Combat.SpendEnergy(), Combat.Start() (+5 more)

### Community 22 - "Prueba manual — Fase 3: gym jugable (parte A aprobada, parte B en curso)"
Cohesion: 0.14
Nodes (13): Comandos de prueba para la IA (caminadora), Comandos de prueba para la IA (MCP, contexto Server), Parte A — Controles, Parte B — Caminadora (unos 3 minutos), Prueba manual — Fase 3: gym jugable (parte A aprobada, parte B en curso), Recorrido (unos 5 minutos), Resultado rápido de la IA — 2026-11-28 (primera versión), Resultado rápido de la IA — ajustes del 2026-11-28 (tarde) (+5 more)

### Community 23 - "Subir las trece animaciones del boxeador"
Cohesion: 0.40
Nodes (4): Estado de esta entrega, Pasos en Studio, sin terminal, Qué está preparado, Subir las trece animaciones del boxeador

### Community 24 - "Prueba manual — Fase 2 provisional y KeyframeSequence"
Cohesion: 0.50
Nodes (3): Comandos que puede ejecutar la IA por MCP, contexto Server, Prueba manual — Fase 2 provisional y KeyframeSequence, Resultado rápido de IA — 2026-11-28

## Knowledge Gaps
- **129 isolated node(s):** `fs`, `path`, `{ lua, lauxlib, lualib, to_luastring, to_jsstring }`, `root`, `L` (+124 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 186 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Training.Start()` connect `TrainingService.lua` to `PlayerDataService.lua`, `Training.client.lua`?**
  _High betweenness centrality (0.021) - this node is a cross-community bridge._
- **Why does `task.spawn()` connect `Training.client.lua` to `PlayerDataService.lua`, `TrainingService.lua`, `CombatService.lua`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Why does `track()` connect `TrainingService.lua` to `Boxer.client.lua`, `CombatService.lua`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **What connects `fs`, `path`, `{ lua, lauxlib, lualib, to_luastring, to_jsstring }` to the rest of the system?**
  _129 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `PlayerDataService.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.13227513227513227 - nodes in this community are weakly interconnected._
- **Should `Training.client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.07386363636363637 - nodes in this community are weakly interconnected._
- **Should `Estado actual del proyecto` be split into smaller, more focused modules?**
  _Cohesion score 0.06451612903225806 - nodes in this community are weakly interconnected._