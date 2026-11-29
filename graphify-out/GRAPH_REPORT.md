# Graph Report - box-game  (2026-11-28)

## Corpus Check
- 64 files · ~187,895 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 3 file(s) not represented in the graph (top: (none) 3)

## Summary
- 435 nodes · 630 edges · 32 communities (19 shown, 9 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 15 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1bdffac7`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- PlayerDataService.lua
- check-data.cjs
- Apparatus.client.lua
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
- BoxDrillsService.lua
- CombatService.lua
- Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)
- Subir las cuarenta y cinco animaciones del boxeador
- Prueba manual — Fase 2 provisional y KeyframeSequence
- Prueba de Fase 1 — cerrada el 2026-11-26
- Guía histórica — gym anterior (2026-11-26)
- CLAUDE.md
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_stats_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_theme_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_gymservice_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_trainingservice_lua
- ApparatusService.lua

## God Nodes (most connected - your core abstractions)
1. `Bitácora` - 32 edges
2. `Decisiones` - 27 edges
3. `Diseño del juego: box-game` - 15 edges
4. `Estado actual del proyecto` - 15 edges
5. `Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)` - 14 edges
6. `Reglas del proyecto (para cualquier IA: Claude Code, Codex, etc.)` - 11 edges
7. `Apparatus.Action()` - 10 edges
8. `Apparatus.Start()` - 10 edges
9. `Combat.Start()` - 9 edges
10. `finish()` - 9 edges

## Surprising Connections (you probably didn't know these)
- `setup()` --calls--> `load()`  [INFERRED]
  tools/check-data.lua → src/ServerScriptService/Services/PlayerDataService.lua
- `maxLevel()` --calls--> `Ranks.LevelCap()`  [INFERRED]
  src/ServerScriptService/Services/ApparatusService.lua → src/ReplicatedStorage/Ranks.lua
- `load()` --calls--> `Schema.New()`  [INFERRED]
  src/ServerScriptService/Services/PlayerDataService.lua → src/ServerScriptService/Services/PlayerDataSchema.lua
- `asset()` --calls--> `Sequences.Build()`  [INFERRED]
  src/ReplicatedStorage/BoxerAnimations.lua → src/ReplicatedStorage/BoxerKeyframes.lua
- `Animations.Bind()` --calls--> `Sequences.Priority()`  [INFERRED]
  src/ReplicatedStorage/BoxerAnimations.lua → src/ReplicatedStorage/BoxerKeyframes.lua

## Import Cycles
- None detected.

## Communities (32 total, 9 thin omitted)

### Community 0 - "PlayerDataService.lua"
Cohesion: 0.14
Nodes (20): game_getservice, script_parent_playerdataschema, Appearance.Validate(), Schema.New(), Schema.Validate(), validNumber(), finish(), load() (+12 more)

### Community 1 - "check-data.cjs"
Cohesion: 0.20
Nodes (9): ref_fs, ref_path, files, fs, L, { lua, lauxlib, lualib, to_luastring, to_jsstring }, path, root (+1 more)

### Community 2 - "Apparatus.client.lua"
Cohesion: 0.08
Nodes (13): replicatedstorage_config_waitforchild, replicatedstorage_waitforchild, build(), newPart(), onSpeedBag(), playAt(), stationKind(), watchHits() (+5 more)

### Community 4 - "Estado actual del proyecto"
Cohesion: 0.06
Nodes (32): Al EMPEZAR cualquier sesión (en este orden), Al TERMINAR (obligatorio, aunque la sesión sea corta), Commits, Criterio de "terminado" por fase, Durante el trabajo, Estructura de carpetas, Lugar de pruebas en Studio (regla obligatoria), Regla de pruebas (+24 more)

### Community 5 - "TreadmillService.lua"
Cohesion: 0.22
Nodes (20): Ranks.LevelCap(), beltSpeed(), besideCFrame(), bikeMax(), bikeStep(), finish(), landingCFrame(), notify() (+12 more)

### Community 6 - "find-plugin-asset.py"
Cohesion: 0.33
Nodes (4): os, pathlib, struct, Read-only search of compressed Roblox plugin models; never imports them into…

### Community 8 - "Boxer.client.lua"
Cohesion: 0.20
Nodes (14): burst(), canAct(), getControls(), impact(), inBox(), minigameOpen(), playAt(), popup() (+6 more)

### Community 12 - "BoxerCombat.lua"
Cohesion: 0.16
Nodes (9): script_parent_boxerkeyframes, script_parent_config_boxer, Animations.Bind(), asset(), Combat.PunchDuration(), Combat.SpeedFactor(), Sequences.Build(), Sequences.Export() (+1 more)

### Community 13 - "BoxerRig.lua"
Cohesion: 0.15
Nodes (9): key(), Rig.AssemblePreview(), Rig.Create(), Rig.Description(), Rig.Dress(), Rig.Gloves(), Rig.Scale(), Physique.Resolve() (+1 more)

### Community 16 - "Diseño del juego: box-game"
Cohesion: 0.07
Nodes (27): 10. Estilo visual, 11. Alcance de la v1, 12. Monetización, 13. Preguntas abiertas, 1. Idea en una frase, 2. Jugador y por qué vuelve, 3. Mecánica central, 4. Bucle de juego (+19 more)

### Community 17 - "Bitácora"
Cohesion: 0.06
Nodes (32): 2026-11-26 16:10 · [claude] · Estructura inicial, 2026-11-26 16:30 · [claude] · Diseño, 2026-11-26 16:36 · [claude] · Diseño, 2026-11-26 16:43 · [codex] · Fase 1, 2026-11-26 16:53 · [codex] · Fase 1, 2026-11-26 17:00 · [codex] · Fase 1, 2026-11-26 17:05 · [codex] · Fase 1, 2026-11-26 17:12 · [codex] · Fase 1 (+24 more)

### Community 18 - "Boxeador: comparación del estilo definitivo"
Cohesion: 0.10
Nodes (18): A — Glenn, B — Athletic Muscle Man, C — Athletic Muscle Body (adidas), Cuatro opciones probadas, D — Superhero, Fase 2 — Parte A: elegir cuerpo, Propuesta de progresión, aún sin aprobar, Receta y observaciones técnicas (+10 more)

### Community 19 - "Decisiones"
Cohesion: 0.07
Nodes (27): 2026-11-26 · [claude] · Commits directos a main, 2026-11-26 · [claude] · Diseño del juego, 2026-11-26 · [claude] · Estructura del repo, 2026-11-26 · [claude] · Fase 1: HUD y pruebas desde MCP, 2026-11-26 · [claude] · Modo práctica y ForgeGUI, 2026-11-26 · [codex] · Datos y stats de Fase 1, 2026-11-26 · [codex] · Espera por candado de otra sesión, 2026-11-26 · [codex] · Fase 1 cerrada y gym de Fase 2 (+19 more)

### Community 20 - "BoxDrillsService.lua"
Cohesion: 0.12
Nodes (20): Bag.Start(), impact(), notify(), reward(), setupPhysics(), bonus(), Drills.Start(), impact() (+12 more)

### Community 21 - "CombatService.lua"
Cohesion: 0.23
Nodes (17): Boxer.Start(), canBlock(), Combat.Block(), Combat.Dodge(), Combat.IsTired(), Combat.Punch(), Combat.ReceiveHit(), Combat.SetEnergy() (+9 more)

### Community 22 - "Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)"
Cohesion: 0.07
Nodes (29): Ajustes del dueño antes de cerrar la Fase 3 (2026-11-28), Comandos de prueba para la IA (caminadora), Comandos de prueba para la IA (MCP, contexto Server), Comandos de prueba para la IA (parte C), Comandos de prueba para la IA (segunda tanda), Comandos de prueba para la IA (zonas), Historial: primera versión con tramos automáticos (reemplazada), Parte A — Controles (+21 more)

### Community 23 - "Subir las cuarenta y cinco animaciones del boxeador"
Cohesion: 0.40
Nodes (4): Estado de esta entrega, Pasos en Studio, sin terminal, Qué está preparado, Subir las cuarenta y cinco animaciones del boxeador

### Community 24 - "Prueba manual — Fase 2 provisional y KeyframeSequence"
Cohesion: 0.50
Nodes (3): Comandos que puede ejecutar la IA por MCP, contexto Server, Prueba manual — Fase 2 provisional y KeyframeSequence, Resultado rápido de IA — 2026-11-28

### Community 32 - "ApparatusService.lua"
Cohesion: 0.30
Nodes (20): Apparatus.Action(), Apparatus.Begin(), Apparatus.ChangeLevel(), Apparatus.Leave(), Apparatus.SetLevel(), Apparatus.Start(), finish(), maxLevel() (+12 more)

## Knowledge Gaps
- **160 isolated node(s):** `fs`, `path`, `{ lua, lauxlib, lualib, to_luastring, to_jsstring }`, `root`, `L` (+155 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 228 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **What connects `fs`, `path`, `{ lua, lauxlib, lualib, to_luastring, to_jsstring }` to the rest of the system?**
  _160 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `PlayerDataService.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.14333333333333334 - nodes in this community are weakly interconnected._
- **Should `Apparatus.client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.08021390374331551 - nodes in this community are weakly interconnected._
- **Should `Estado actual del proyecto` be split into smaller, more focused modules?**
  _Cohesion score 0.05714285714285714 - nodes in this community are weakly interconnected._
- **Should `BoxerRig.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.14761904761904762 - nodes in this community are weakly interconnected._
- **Should `Diseño del juego: box-game` be split into smaller, more focused modules?**
  _Cohesion score 0.07142857142857142 - nodes in this community are weakly interconnected._
- **Should `Bitácora` be split into smaller, more focused modules?**
  _Cohesion score 0.06060606060606061 - nodes in this community are weakly interconnected._