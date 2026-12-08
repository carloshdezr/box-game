# Graph Report - box-game  (2026-12-08)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 599 nodes · 900 edges · 48 communities (24 shown, 24 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 19 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `65781e58`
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
- BoxerCombat.lua
- TreadmillService.lua
- ReplicatedStorage/BoxingMotion.lua
- BoxerRig.lua
- Boxer.client.lua
- Diseño del juego: box-game
- Bitácora
- Boxeador: comparación del estilo definitivo
- Decisiones
- FightService.lua
- ApparatusService.lua
- Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)
- Subir las cincuenta y uno animaciones del boxeador
- Prueba manual — Fase 2 provisional y KeyframeSequence
- Prueba de Fase 1 — cerrada el 2026-11-26
- Guía histórica — gym anterior (2026-11-26)
- CLAUDE.md
- Prueba manual — Fase 4: combate contra NPC
- Parte A — Personaje
- Recursos subidos a la cuenta de Carlos (avatares generados)

## God Nodes (most connected - your core abstractions)
1. `Bitácora` - 42 edges
2. `Decisiones` - 34 edges
3. `Estado actual del proyecto` - 16 edges
4. `Diseño del juego: box-game` - 15 edges
5. `Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)` - 14 edges
6. `Fight.Begin()` - 12 edges
7. `Reglas del proyecto (para cualquier IA: Claude Code, Codex, etc.)` - 11 edges
8. `Combat.Start()` - 11 edges
9. `Apparatus.Action()` - 10 edges
10. `Apparatus.Start()` - 10 edges

## Surprising Connections (you probably didn't know these)
- `setup()` --calls--> `load()`  [INFERRED]
  tools/check-data.lua → src/ServerScriptService/Services/PlayerDataService.lua
- `Fight.Begin()` --calls--> `Brain.new()`  [INFERRED]
  src/ServerScriptService/Services/FightService.lua → src/ServerScriptService/Services/NpcBrain.lua
- `load()` --calls--> `Schema.New()`  [INFERRED]
  src/ServerScriptService/Services/PlayerDataService.lua → src/ServerScriptService/Services/PlayerDataSchema.lua
- `Rig.Scale()` --calls--> `Physique.Resolve()`  [INFERRED]
  src/ReplicatedStorage/BoxerRig.lua → src/ReplicatedStorage/Config/Physique.lua
- `Animations.Bind()` --calls--> `Motion.Key()`  [INFERRED]
  src/ReplicatedStorage/BoxerAnimations.lua → src/ReplicatedStorage/BoxingMotion.lua

## Import Cycles
- None detected.

## Communities (48 total, 24 thin omitted)

### Community 0 - "PlayerDataService.lua"
Cohesion: 0.14
Nodes (18): Appearance.Validate(), Schema.New(), Schema.Validate(), validNumber(), finish(), load(), publish(), save() (+10 more)

### Community 1 - "check-data.cjs"
Cohesion: 0.18
Nodes (7): files, fs, L, { lua, lauxlib, lualib, to_luastring, to_jsstring }, path, root, scan()

### Community 2 - "Apparatus.client.lua"
Cohesion: 0.07
Nodes (15): build(), newPart(), onSpeedBag(), playAt(), stationKind(), watchHits(), menuOpen(), step() (+7 more)

### Community 3 - "BoxDrillsService.lua"
Cohesion: 0.11
Nodes (19): bonus(), Drills.Start(), impact(), notify(), resolveReturn(), reward(), setStreak(), setupBag() (+11 more)

### Community 4 - "Estado actual del proyecto"
Cohesion: 0.06
Nodes (33): Al EMPEZAR cualquier sesión (en este orden), Al TERMINAR (obligatorio, aunque la sesión sea corta), Commits, Criterio de "terminado" por fase, Durante el trabajo, Estructura de carpetas, Lugar de pruebas en Studio (regla obligatoria), Regla de pruebas (+25 more)

### Community 5 - "CombatService.lua"
Cohesion: 0.20
Nodes (24): canBlock(), characterOf(), Combat.AddFighter(), Combat.Block(), Combat.Dodge(), Combat.Feint(), Combat.HasCounter(), Combat.IsTired() (+16 more)

### Community 6 - "convertir_r15.py"
Cohesion: 0.13
Nodes (11): entries(), lua_value(), convert(), hand_height(), hand_reach(), matrix_to_quat(), quat_to_matrix(), roblox() (+3 more)

### Community 8 - "BoxerCombat.lua"
Cohesion: 0.10
Nodes (16): Combat.Dodge(), Combat.DodgeSpec(), Combat.PunchDuration(), Combat.Shove(), Combat.SpeedFactor(), Bag.Start(), impact(), notify() (+8 more)

### Community 11 - "TreadmillService.lua"
Cohesion: 0.19
Nodes (20): Ranks.LevelCap(), beltSpeed(), besideCFrame(), bikeMax(), bikeStep(), finish(), landingCFrame(), notify() (+12 more)

### Community 12 - "ReplicatedStorage/BoxingMotion.lua"
Cohesion: 0.11
Nodes (14): Animations.Bind(), asset(), buildCaptured(), captured(), Sequences.Build(), Sequences.Export(), Sequences.Priority(), angles() (+6 more)

### Community 13 - "BoxerRig.lua"
Cohesion: 0.13
Nodes (15): asset(), build(), key(), playerColor(), Rig.AssemblePreview(), Rig.Belt(), Rig.Create(), Rig.Dress() (+7 more)

### Community 14 - "Boxer.client.lua"
Cohesion: 0.16
Nodes (19): addShake(), burst(), canAct(), getControls(), impact(), impactSound(), inBox(), inWindup() (+11 more)

### Community 16 - "Diseño del juego: box-game"
Cohesion: 0.07
Nodes (28): 10. Estilo visual, 11. Alcance de la v1, 12. Monetización, 13. Preguntas abiertas, 1. Idea en una frase, 2. Jugador y por qué vuelve, 3. Mecánica central, 4. Bucle de juego (+20 more)

### Community 17 - "Bitácora"
Cohesion: 0.05
Nodes (42): 2026-11-26 16:10 · [claude] · Estructura inicial, 2026-11-26 16:30 · [claude] · Diseño, 2026-11-26 16:36 · [claude] · Diseño, 2026-11-26 16:43 · [codex] · Fase 1, 2026-11-26 16:53 · [codex] · Fase 1, 2026-11-26 17:00 · [codex] · Fase 1, 2026-11-26 17:05 · [codex] · Fase 1, 2026-11-26 17:12 · [codex] · Fase 1 (+34 more)

### Community 18 - "Boxeador: comparación del estilo definitivo"
Cohesion: 0.10
Nodes (18): A — Glenn, B — Athletic Muscle Man, C — Athletic Muscle Body (adidas), Cuatro opciones probadas, D — Superhero, Fase 2 — Parte A: elegir cuerpo, Propuesta de progresión, aún sin aprobar, Receta y observaciones técnicas (+10 more)

### Community 19 - "Decisiones"
Cohesion: 0.06
Nodes (34): 2026-11-26 · [claude] · Commits directos a main, 2026-11-26 · [claude] · Diseño del juego, 2026-11-26 · [claude] · Estructura del repo, 2026-11-26 · [claude] · Fase 1: HUD y pruebas desde MCP, 2026-11-26 · [claude] · Modo práctica y ForgeGUI, 2026-11-26 · [codex] · Datos y stats de Fase 1, 2026-11-26 · [codex] · Espera por candado de otra sesión, 2026-11-26 · [codex] · Fase 1 cerrada y gym de Fase 2 (+26 more)

### Community 20 - "FightService.lua"
Cohesion: 0.20
Nodes (19): bell(), cleanDamage(), cleanup(), Fight.Begin(), Fight.BuildRing(), Fight.Debug(), Fight.Start(), Fight.Stop() (+11 more)

### Community 21 - "ApparatusService.lua"
Cohesion: 0.30
Nodes (20): Apparatus.Action(), Apparatus.Begin(), Apparatus.ChangeLevel(), Apparatus.Leave(), Apparatus.SetLevel(), Apparatus.Start(), finish(), maxLevel() (+12 more)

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

### Community 53 - "Parte A — Personaje"
Cohesion: 0.22
Nodes (8): Forma 1 — Mejor combinación de catálogo (lo que ya se intentó, más pulido), Forma 2 — Avatar generado con la IA de Roblox (desde Studio), Forma 3 — Modelo hecho a medida (encargo a un modelador 3D), Lo que necesito que decidas, Parte A — Personaje, Parte B — Sensación de impacto (se puede hacer ya, sin cambiar el personaje), Propuesta: personaje definitivo y sensación de impacto, Recomendación: **Forma 2**, con la Forma 3 de respaldo

### Community 54 - "Recursos subidos a la cuenta de Carlos (avatares generados)"
Cohesion: 0.40
Nodes (4): Candidato A — «Boxeador Candidato A» (2026-11-30) — PARA ARCHIVAR, Candidato B — «Boxeador Candidato B» (2026-11-30) — EN USO, no archivar, Cómo archivarlos, Recursos subidos a la cuenta de Carlos (avatares generados)

## Knowledge Gaps
- **24 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `trackNpc()` connect `ReplicatedStorage/BoxingMotion.lua` to `Boxer.client.lua`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **Should `PlayerDataService.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.14 - nodes in this community are weakly interconnected._
- **Should `Apparatus.client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.06951219512195123 - nodes in this community are weakly interconnected._
- **Should `BoxDrillsService.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.11290322580645161 - nodes in this community are weakly interconnected._
- **Should `Estado actual del proyecto` be split into smaller, more focused modules?**
  _Cohesion score 0.05555555555555555 - nodes in this community are weakly interconnected._
- **Should `convertir_r15.py` be split into smaller, more focused modules?**
  _Cohesion score 0.12962962962962962 - nodes in this community are weakly interconnected._
- **Should `BoxerCombat.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.10052910052910052 - nodes in this community are weakly interconnected._