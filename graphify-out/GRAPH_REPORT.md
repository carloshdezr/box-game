# Graph Report - box-game  (2026-12-08)

## Corpus Check
- 110 files · ~1,178,812 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 18 file(s) not represented in the graph (top: .fbx 15, (none) 3)

## Summary
- 774 nodes · 1164 edges · 76 communities (30 shown, 25 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 43 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `0f6a0e43`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- PlayerDataService.lua
- check-data.cjs
- Apparatus.client.lua
- BoxDrillsService.lua
- Estado actual del proyecto
- CombatService.lua
- convertir_r15.py
- UIKit.lua
- BoxerKeyframes.lua
- ApparatusService.lua
- Boxer.client.lua
- BoxerRig.lua
- Reglas del proyecto (para cualquier IA: Claude Code, Codex, etc.)
- prepare-animation-editor.lua
- Diseño del juego: box-game
- Bitácora
- Boxeador: comparación del estilo definitivo
- Decisiones
- FightService.lua
- BoxerCombat.lua
- Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)
- Subir las cincuenta y uno animaciones del boxeador
- Prueba manual — Fase 2 provisional y KeyframeSequence
- Prueba de Fase 1 — cerrada el 2026-11-26
- Guía histórica — gym anterior (2026-11-26)
- CLAUDE.md
- Prueba manual — Fase 4: combate contra NPC
- GymDecor.lua
- compare_heads.luau
- Propuesta: solo boxeo — aprobada el 2026-12-08
- review_gloves.luau
- COMPARACION_GUANTES.md
- sync_files.sh
- Parte A — Personaje
- Recursos subidos a la cuenta de Carlos (avatares generados)
- c_users_carlos_documents_box_box_game_src_replicatedstorage_boxercombat_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_boxerrig_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_boxer_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_boxingmotion_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_combat_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_fight_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_gym_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_physique_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_stats_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_config_theme_lua
- c_users_carlos_documents_box_box_game_src_replicatedstorage_ranks_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_boxerservice_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_combatservice_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_fightservice_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_playerdataservice_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_trainingservice_lua
- c_users_carlos_documents_box_box_game_src_serverscriptservice_services_zoneservice_lua
- Recursos usados de la Creator Store
- PROMPT_PENDIENTE.md
- ReplicatedStorage/BoxingMotion.lua

## God Nodes (most connected - your core abstractions)
1. `Bitácora` - 55 edges
2. `Decisiones` - 45 edges
3. `Estado actual del proyecto` - 24 edges
4. `Fight.Begin()` - 16 edges
5. `Diseño del juego: box-game` - 15 edges
6. `Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)` - 14 edges
7. `characterOf()` - 13 edges
8. `part()` - 13 edges
9. `stateFor()` - 11 edges
10. `publish()` - 11 edges

## Surprising Connections (you probably didn't know these)
- `Fight.Begin()` --calls--> `Brain.new()`  [INFERRED]
  src/ServerScriptService/Services/FightService.lua → src/ServerScriptService/Services/NpcBrain.lua
- `setup()` --calls--> `load()`  [INFERRED]
  tools/check-data.lua → src/ServerScriptService/Services/PlayerDataService.lua
- `trackNpc()` --calls--> `Animations.Bind()`  [INFERRED]
  src/StarterPlayer/StarterPlayerScripts/Boxer.client.lua → src/ReplicatedStorage/BoxerAnimations.lua
- `Rig.Scale()` --calls--> `Physique.Resolve()`  [INFERRED]
  src/ReplicatedStorage/BoxerRig.lua → src/ReplicatedStorage/Config/Physique.lua
- `makeNpc()` --calls--> `Rig.Create()`  [INFERRED]
  src/ServerScriptService/Services/FightService.lua → src/ReplicatedStorage/BoxerRig.lua

## Import Cycles
- None detected.

## Communities (76 total, 25 thin omitted)

### Community 0 - "PlayerDataService.lua"
Cohesion: 0.12
Nodes (23): game_getservice, script_parent_playerdataschema, Appearance.Validate(), effect(), Service.Start(), Schema.New(), Schema.Validate(), validNumber() (+15 more)

### Community 1 - "check-data.cjs"
Cohesion: 0.20
Nodes (9): ref_fs, ref_path, files, fs, L, { lua, lauxlib, lualib, to_luastring, to_jsstring }, path, root (+1 more)

### Community 2 - "Apparatus.client.lua"
Cohesion: 0.25
Nodes (6): build(), newPart(), onSpeedBag(), playAt(), stationKind(), watchHits()

### Community 3 - "BoxDrillsService.lua"
Cohesion: 0.09
Nodes (22): Rig.AssemblePreview(), bonus(), Drills.Start(), notify(), resolveReturn(), reward(), setStreak(), setupBag() (+14 more)

### Community 4 - "Estado actual del proyecto"
Cohesion: 0.07
Nodes (28): Avance de Fase 1, Avance de Fase 2: boxeador y animaciones, Avance de Fase 3, Avance de Fase 4: combate contra NPC, Base ya hecha (versión anterior del gym, se reutiliza en la Fase 3), Checklist adicional de Fase 8 (prepublicación), Checklist de fases, Estado actual del proyecto (+20 more)

### Community 5 - "CombatService.lua"
Cohesion: 0.18
Nodes (29): canBlock(), characterOf(), Combat.AddFighter(), Combat.Block(), Combat.Dodge(), Combat.Feint(), Combat.HasCounter(), Combat.IsTired() (+21 more)

### Community 6 - "convertir_r15.py"
Cohesion: 0.09
Nodes (21): bpy, json, math, numpy, os, pathlib, struct, sys (+13 more)

### Community 7 - "UIKit.lua"
Cohesion: 0.05
Nodes (42): config_waitforchild, replicatedstorage_config_waitforchild, replicatedstorage_waitforchild, ensure(), fadeAll(), Kit.AutoScale(), Kit.Bar(), Kit.Button() (+34 more)

### Community 8 - "BoxerKeyframes.lua"
Cohesion: 0.16
Nodes (15): script_parent_boxerkeyframes, script_parent_boxingmotion, script_parent_combat, script_parent_config_boxer, script_parent_config_combat, Animations.Bind(), asset(), buildCaptured() (+7 more)

### Community 11 - "ApparatusService.lua"
Cohesion: 0.15
Nodes (25): script_parent_config_stats, script_parent_config_training, Ranks.LevelCap(), Apparatus.Action(), Apparatus.Begin(), Apparatus.ChangeLevel(), Apparatus.Leave(), Apparatus.SetLevel() (+17 more)

### Community 12 - "Boxer.client.lua"
Cohesion: 0.15
Nodes (24): Kit.TextStroke(), addShake(), burst(), canAct(), canPunch(), combatSignals(), getControls(), impact() (+16 more)

### Community 13 - "BoxerRig.lua"
Cohesion: 0.25
Nodes (13): asset(), build(), key(), playerColor(), Rig.Belt(), Rig.Create(), Rig.Dress(), Rig.Gloves() (+5 more)

### Community 14 - "Reglas del proyecto (para cualquier IA: Claude Code, Codex, etc.)"
Cohesion: 0.07
Nodes (23): Al EMPEZAR cualquier sesión (en este orden), Al TERMINAR (obligatorio, aunque la sesión sea corta), Commits, Criterio de "terminado" por fase, Durante el trabajo, Estructura de carpetas, Lugar de pruebas en Studio (regla obligatoria), Regla de pruebas (+15 more)

### Community 16 - "Diseño del juego: box-game"
Cohesion: 0.05
Nodes (35): 10. Estilo visual, 11. Alcance de la v1, 12. Monetización, 13. Preguntas abiertas, 1. Idea en una frase, 2. Jugador y por qué vuelve, 3. Mecánica central, 4. Bucle de juego (+27 more)

### Community 17 - "Bitácora"
Cohesion: 0.04
Nodes (55): 2026-11-26 16:10 · [claude] · Estructura inicial, 2026-11-26 16:30 · [claude] · Diseño, 2026-11-26 16:36 · [claude] · Diseño, 2026-11-26 16:43 · [codex] · Fase 1, 2026-11-26 16:53 · [codex] · Fase 1, 2026-11-26 17:00 · [codex] · Fase 1, 2026-11-26 17:05 · [codex] · Fase 1, 2026-11-26 17:12 · [codex] · Fase 1 (+47 more)

### Community 18 - "Boxeador: comparación del estilo definitivo"
Cohesion: 0.10
Nodes (18): A — Glenn, B — Athletic Muscle Man, C — Athletic Muscle Body (adidas), Cuatro opciones probadas, D — Superhero, Fase 2 — Parte A: elegir cuerpo, Propuesta de progresión, aún sin aprobar, Receta y observaciones técnicas (+10 more)

### Community 19 - "Decisiones"
Cohesion: 0.04
Nodes (45): 2026-11-26 · [claude] · Commits directos a main, 2026-11-26 · [claude] · Diseño del juego, 2026-11-26 · [claude] · Estructura del repo, 2026-11-26 · [claude] · Fase 1: HUD y pruebas desde MCP, 2026-11-26 · [claude] · Modo práctica y ForgeGUI, 2026-11-26 · [codex] · Datos y stats de Fase 1, 2026-11-26 · [codex] · Espera por candado de otra sesión, 2026-11-26 · [codex] · Fase 1 cerrada y gym de Fase 2 (+37 more)

### Community 20 - "FightService.lua"
Cohesion: 0.17
Nodes (27): script_parent_npcbrain, available(), bell(), buildRing(), callNext(), cleanDamage(), cleanup(), Fight.Begin() (+19 more)

### Community 21 - "BoxerCombat.lua"
Cohesion: 0.10
Nodes (13): Combat.Dodge(), Combat.DodgeSpec(), Combat.PunchDuration(), Combat.Shove(), Combat.SpeedFactor(), Bag.Start(), impact(), notify() (+5 more)

### Community 22 - "Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)"
Cohesion: 0.07
Nodes (29): Ajustes del dueño antes de cerrar la Fase 3 (2026-11-28), Comandos de prueba para la IA (caminadora), Comandos de prueba para la IA (MCP, contexto Server), Comandos de prueba para la IA (parte C), Comandos de prueba para la IA (segunda tanda), Comandos de prueba para la IA (zonas), Historial: primera versión con tramos automáticos (reemplazada), Parte A — Controles (+21 more)

### Community 23 - "Subir las cincuenta y uno animaciones del boxeador"
Cohesion: 0.40
Nodes (4): Estado de esta entrega, Pasos en Studio, sin terminal, Qué está preparado, Subir las cincuenta y uno animaciones del boxeador

### Community 24 - "Prueba manual — Fase 2 provisional y KeyframeSequence"
Cohesion: 0.50
Nodes (3): Comandos que puede ejecutar la IA por MCP, contexto Server, Prueba manual — Fase 2 provisional y KeyframeSequence, Resultado rápido de IA — 2026-11-28

### Community 34 - "Prueba manual — Fase 4: combate contra NPC"
Cohesion: 0.22
Nodes (8): Comandos de prueba para la IA (contexto Server), Controles nuevos al estilo UBG (2026-11-30, unos 6 minutos), Prueba manual — Fase 4: combate contra NPC, Recorrido (unos 6 minutos), Resultado rápido de la IA (2026-11-29), Resultado rápido de la IA — controles nuevos (2026-11-30), Valores fáciles de ajustar, Valores fáciles de ajustar (controles nuevos)

### Community 46 - "GymDecor.lua"
Cohesion: 0.33
Nodes (22): arena(), at(), ball(), banners(), bleachers(), ceiling(), cylinderY(), Decor.Build() (+14 more)

### Community 47 - "compare_heads.luau"
Cohesion: 0.20
Nodes (14): rs_boxerkeyframes, rs_boxerrig, rs_config_boxer, rs_config_character, _G.GloveReview.show(), pose(), sample(), build() (+6 more)

### Community 48 - "Propuesta: solo boxeo — aprobada el 2026-12-08"
Cohesion: 0.33
Nodes (5): Dependencias y riesgos, Entrenamiento propuesto, Inventario y destino propuesto, Orden, solo después del OK, Propuesta: solo boxeo — aprobada el 2026-12-08

### Community 53 - "Parte A — Personaje"
Cohesion: 0.22
Nodes (8): Forma 1 — Mejor combinación de catálogo (lo que ya se intentó, más pulido), Forma 2 — Avatar generado con la IA de Roblox (desde Studio), Forma 3 — Modelo hecho a medida (encargo a un modelador 3D), Lo que necesito que decidas, Parte A — Personaje, Parte B — Sensación de impacto (se puede hacer ya, sin cambiar el personaje), Propuesta: personaje definitivo y sensación de impacto, Recomendación: **Forma 2**, con la Forma 3 de respaldo

### Community 54 - "Recursos subidos a la cuenta de Carlos (avatares generados)"
Cohesion: 0.40
Nodes (4): Candidato A — «Boxeador Candidato A» (2026-11-30) — PARA ARCHIVAR, Candidato B — «Boxeador Candidato B» (2026-11-30) — EN USO, no archivar, Cómo archivarlos, Recursos subidos a la cuenta de Carlos (avatares generados)

### Community 73 - "Recursos usados de la Creator Store"
Cohesion: 0.40
Nodes (4): Pulido visual final 2026-12-08 · [claude], Recursos anteriores (elegidos antes de esta revisión), Recursos usados de la Creator Store, Revisión visual 2026-12-08 · [claude]

### Community 75 - "ReplicatedStorage/BoxingMotion.lua"
Cohesion: 0.26
Nodes (11): script_parent_config_boxercatalog, script_parent_config_boxingmotion, script_parent_config_character, script_parent_config_physique, angles(), arm(), joint(), Motion.Build() (+3 more)

## Knowledge Gaps
- **250 isolated node(s):** `fs`, `path`, `{ lua, lauxlib, lualib, to_luastring, to_jsstring }`, `root`, `L` (+245 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 384 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **25 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Motion.Key()` connect `BoxerKeyframes.lua` to `ReplicatedStorage/BoxingMotion.lua`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Why does `trackNpc()` connect `BoxerKeyframes.lua` to `Boxer.client.lua`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **What connects `fs`, `path`, `{ lua, lauxlib, lualib, to_luastring, to_jsstring }` to the rest of the system?**
  _250 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `PlayerDataService.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.1206896551724138 - nodes in this community are weakly interconnected._
- **Should `BoxDrillsService.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.0945945945945946 - nodes in this community are weakly interconnected._
- **Should `Estado actual del proyecto` be split into smaller, more focused modules?**
  _Cohesion score 0.07142857142857142 - nodes in this community are weakly interconnected._
- **Should `convertir_r15.py` be split into smaller, more focused modules?**
  _Cohesion score 0.0907258064516129 - nodes in this community are weakly interconnected._