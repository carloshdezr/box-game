# Graph Report - box-game  (2026-12-12)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1160 nodes · 2009 edges · 108 communities (55 shown, 53 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 112 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Alcance de actualización
Incluye cambios de Jogging y herramientas medir_paso/probar_paso del árbol de trabajo. Extracción AST sin LLM; los clips de datos no siempre generan símbolos.

## Graph Freshness
- Built from commit: `50c57227`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- PlayerDataService.lua
- check-data.cjs
- UIKit.lua
- CombatService.lua
- Estado actual del proyecto
- paint.py
- os
- replicatedstorage_config_waitforchild
- BoxerCombat.lua
- Boxer.client.lua
- personaje_lowpoly.py
- BoxerRig.lua
- Reglas del proyecto (para cualquier IA: Claude Code, Codex, etc.)
- Diseño del juego: box-game
- Bitácora
- Boxeador: comparación del estilo definitivo
- Decisiones
- FightService.lua
- GymDecor.lua
- Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)
- Subir las cincuenta y uno animaciones del boxeador
- Prueba manual — Fase 2 provisional y KeyframeSequence
- Prueba de Fase 1 — cerrada el 2026-11-26
- Guía histórica — gym anterior (2026-11-26)
- CLAUDE.md
- Prueba manual — Fase 4: combate contra NPC
- GymArt.lua
- compare_heads.luau
- Propuesta: solo boxeo — aprobada el 2026-12-08
- armar_chatgpt.py
- COMPARACION_GUANTES.md
- sys
- numpy
- Parte A — Personaje
- Recursos subidos a la cuenta de Carlos (avatares generados)
- json
- FightIntro.client.lua
- Apparatus.client.lua
- Crates.client.lua
- subprocess
- StatsHUD.client.lua
- FightHUD.client.lua
- SignKit.lua
- Main.server.lua
- Stations.client.lua
- ApparatusService.lua
- materiales.py
- tapar_uniones.py
- ESTADO.md
- paint
- Revisión del personaje B · 2026-12-08
- EconomyService.lua
- Avance de Fase 3
- Recursos usados de la Creator Store
- PROMPT_PENDIENTE.md
- review_body.luau
- CosmeticPreview.lua
- README.md
- BoxDrillsService.lua
- ZoneBanner.client.lua
- medir.sh
- sync_files.sh
- NpcBrain.lua
- BagService.lua
- LeaderboardService.lua
- Appearance.client.lua

## God Nodes (most connected - your core abstractions)
1. `Bitácora` - 55 edges
2. `Decisiones` - 45 edges
3. `Estado actual del proyecto` - 24 edges
4. `Fight.Begin()` - 16 edges
5. `part()` - 16 edges
6. `Diseño del juego: box-game` - 15 edges
7. `characterOf()` - 14 edges
8. `Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)` - 14 edges
9. `Kit.TextStroke()` - 13 edges
10. `buildShop()` - 13 edges

## Surprising Connections (you probably didn't know these)
- `check.make()` --calls--> `Rig.Create()`  [INFERRED]
  tools/review_gloves.luau → src/ReplicatedStorage/BoxerRig.lua
- `build()` --calls--> `Rig.Create()`  [INFERRED]
  tools/compare_heads.luau → src/ReplicatedStorage/BoxerRig.lua
- `check.model()` --calls--> `Rig.Create()`  [INFERRED]
  tools/review_body.luau → src/ReplicatedStorage/BoxerRig.lua
- `build()` --calls--> `Rig.Gloves()`  [INFERRED]
  tools/compare_heads.luau → src/ReplicatedStorage/BoxerRig.lua
- `check.measure()` --calls--> `at()`  [INFERRED]
  tools/review_body.luau → src/ServerScriptService/Services/GymDecor.lua

## Import Cycles
- None detected.

## Communities (108 total, 53 thin omitted)

### Community 0 - "PlayerDataService.lua"
Cohesion: 0.10
Nodes (33): Appearance.Validate(), effect(), Service.Start(), Schema.New(), Schema.Validate(), validNumber(), finish(), load() (+25 more)

### Community 1 - "check-data.cjs"
Cohesion: 0.18
Nodes (7): files, fs, L, { lua, lauxlib, lualib, to_luastring, to_jsstring }, path, root, scan()

### Community 2 - "UIKit.lua"
Cohesion: 0.15
Nodes (21): ensure(), Kit.Asset(), Kit.AutoScale(), Kit.Bar(), Kit.Button(), Kit.Corner(), Kit.CurrentScale(), Kit.Gradient() (+13 more)

### Community 3 - "CombatService.lua"
Cohesion: 0.17
Nodes (31): canBlock(), characterOf(), Combat.AddFighter(), Combat.Block(), Combat.Dodge(), Combat.Feint(), Combat.HasCounter(), Combat.IsTired() (+23 more)

### Community 4 - "Estado actual del proyecto"
Cohesion: 0.09
Nodes (23): Avance de Fase 1, Avance de Fase 2: boxeador y animaciones, Avance de Fase 4: combate contra NPC, Base ya hecha (versión anterior del gym, se reutiliza en la Fase 3), Checklist adicional de Fase 8 (prepublicación), Checklist de fases, Estado actual del proyecto, Fase 2 provisional: Parte B (+15 more)

### Community 5 - "paint.py"
Cohesion: 0.10
Nodes (19): blur3d(), body(), cap_patches(), cel(), classify(), collar(), fill(), gaussian_filter() (+11 more)

### Community 6 - "os"
Cohesion: 0.26
Nodes (3): clip_for(), foot_speed(), main()

### Community 7 - "replicatedstorage_config_waitforchild"
Cohesion: 0.13
Nodes (7): scan(), track(), menuOpen(), step(), build(), floatGain(), formatAmount()

### Community 8 - "BoxerCombat.lua"
Cohesion: 0.16
Nodes (5): Combat.Dodge(), Combat.DodgeSpec(), Combat.PunchDuration(), Combat.Shove(), Combat.SpeedFactor()

### Community 11 - "Boxer.client.lua"
Cohesion: 0.06
Nodes (48): AnimeFX.Hit(), AnimeFX.KO(), AnimeFX.Screen(), billboard(), ensure(), holder(), impactFrame(), scale() (+40 more)

### Community 12 - "personaje_lowpoly.py"
Cohesion: 0.12
Nodes (21): back_clumps(), box(), clumps(), face(), feat(), hair_alto(), hair_atras(), hair_base() (+13 more)

### Community 13 - "BoxerRig.lua"
Cohesion: 0.11
Nodes (28): activeSpec(), asset(), build(), flatPart(), key(), playerColor(), rgb(), Rig.Belt() (+20 more)

### Community 14 - "Reglas del proyecto (para cualquier IA: Claude Code, Codex, etc.)"
Cohesion: 0.18
Nodes (11): Al EMPEZAR cualquier sesión (en este orden), Al TERMINAR (obligatorio, aunque la sesión sea corta), Commits, Criterio de "terminado" por fase, Durante el trabajo, Estructura de carpetas, Lugar de pruebas en Studio (regla obligatoria), Regla de pruebas (+3 more)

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
Cohesion: 0.14
Nodes (28): Rig.Launch(), available(), bell(), buildRing(), callNext(), cleanDamage(), cleanup(), exitRing() (+20 more)

### Community 21 - "GymDecor.lua"
Cohesion: 0.28
Nodes (27): at(), ball(), banners(), ceiling(), corridor(), crateShop(), cylinderY(), Decor.Build() (+19 more)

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

### Community 46 - "GymArt.lua"
Cohesion: 0.24
Nodes (22): applyLobby(), applyZone(), basePlate(), deco(), dodgeRope(), doubleEnd(), ellipsoid(), footOf() (+14 more)

### Community 47 - "compare_heads.luau"
Cohesion: 0.17
Nodes (10): _G.GloveReview.show(), pose(), sample(), build(), faceGap(), _G.HeadReview.show(), _G.HeadReview.sweep(), label() (+2 more)

### Community 48 - "Propuesta: solo boxeo — aprobada el 2026-12-08"
Cohesion: 0.33
Nodes (5): Dependencias y riesgos, Entrenamiento propuesto, Inventario y destino propuesto, Orden, solo después del OK, Propuesta: solo boxeo — aprobada el 2026-12-08

### Community 49 - "armar_chatgpt.py"
Cohesion: 0.15
Nodes (9): bounds(), color(), geometry(), join(), make(), material(), obj_bounds(), obj_center() (+1 more)

### Community 51 - "sys"
Cohesion: 0.15
Nodes (4): ring_y(), build(), cap_normals(), read_obj()

### Community 52 - "numpy"
Cohesion: 0.25
Nodes (13): encode(), load(), convert(), hand_height(), hand_reach(), matrix_to_quat(), qmul(), quat_to_matrix() (+5 more)

### Community 53 - "Parte A — Personaje"
Cohesion: 0.22
Nodes (8): Forma 1 — Mejor combinación de catálogo (lo que ya se intentó, más pulido), Forma 2 — Avatar generado con la IA de Roblox (desde Studio), Forma 3 — Modelo hecho a medida (encargo a un modelador 3D), Lo que necesito que decidas, Parte A — Personaje, Parte B — Sensación de impacto (se puede hacer ya, sin cambiar el personaje), Propuesta: personaje definitivo y sensación de impacto, Recomendación: **Forma 2**, con la Forma 3 de respaldo

### Community 54 - "Recursos subidos a la cuenta de Carlos (avatares generados)"
Cohesion: 0.40
Nodes (4): Candidato A — «Boxeador Candidato A» (2026-11-30) — PARA ARCHIVAR, Candidato B — «Boxeador Candidato B» (2026-11-30) — EN USO, no archivar, Cómo archivarlos, Recursos subidos a la cuenta de Carlos (avatares generados)

### Community 55 - "json"
Cohesion: 0.16
Nodes (4): lua_value(), call(), rpc(), studio()

### Community 56 - "FightIntro.client.lua"
Cohesion: 0.20
Nodes (3): portrait(), rivalPortrait(), text()

### Community 57 - "Apparatus.client.lua"
Cohesion: 0.25
Nodes (6): build(), newPart(), onSpeedBag(), playAt(), stationKind(), watchHits()

### Community 58 - "Crates.client.lua"
Cohesion: 0.24
Nodes (17): Kit.SkinButton(), Kit.TextStroke(), Kit.Title(), touchButton(), buildInventory(), buildShop(), itemCard(), itemIcon() (+9 more)

### Community 60 - "StatsHUD.client.lua"
Cohesion: 0.28
Nodes (5): float(), format(), refresh(), applyLayout(), watchViewport()

### Community 61 - "FightHUD.client.lua"
Cohesion: 0.17
Nodes (10): Kit.Pop(), Kit.SetBar(), popup(), bannerPop(), bar(), fill(), label(), panel() (+2 more)

### Community 62 - "SignKit.lua"
Cohesion: 0.50
Nodes (7): corner(), shade(), Sign.Board(), Sign.Plate(), Sign.Surface(), stroke(), text()

### Community 63 - "Main.server.lua"
Cohesion: 0.19
Nodes (4): Gym.Build(), update(), Zone.Find(), Zone.InsideBy()

### Community 64 - "Stations.client.lua"
Cohesion: 0.32
Nodes (3): playAt(), popup(), watchCharacter()

### Community 65 - "ApparatusService.lua"
Cohesion: 0.20
Nodes (20): Ranks.LevelCap(), Apparatus.Action(), Apparatus.Begin(), Apparatus.ChangeLevel(), Apparatus.Leave(), Apparatus.SetLevel(), Apparatus.Start(), finish() (+12 more)

### Community 66 - "materiales.py"
Cohesion: 0.43
Nodes (7): C(), classify(), color_path(), hash3(), height(), main(), value_noise()

### Community 67 - "tapar_uniones.py"
Cohesion: 0.33
Nodes (3): cap(), load(), loops_of()

### Community 68 - "ESTADO.md"
Cohesion: 0.29
Nodes (4): Prueba rápida: club solo boxeo, Recorrido manual de Carlos, Resultado automático, Tiempos iniciales calculados

### Community 69 - "paint"
Cohesion: 0.43
Nodes (4): box(), cover(), paint(), seg()

### Community 70 - "Revisión del personaje B · 2026-12-08"
Cohesion: 0.33
Nodes (6): Capturas, Esquive: causa y solución, Guardia y caminar, Prueba manual corta, Revisión del personaje B · 2026-12-08, Validación y límites

### Community 71 - "EconomyService.lua"
Cohesion: 0.12
Nodes (21): Cosmetics.EmoteOf(), Cosmetics.Item(), Cosmetics.Pool(), allowedPaid(), applyGloves(), Economy.Award(), Economy.FightEnded(), Economy.PlayEmote() (+13 more)

### Community 72 - "Avance de Fase 3"
Cohesion: 0.40
Nodes (5): Avance de Fase 3, Parte A: golpes y saco — CERRADA el 2026-11-28 (aprobada por el dueño: golpes, esquive, guardia con ruptura y cámara), Parte B: caminadora, pesas y pera, Parte C: repetición con ritmo y cuerda para saltar, Zonas y gym grande (cambio del dueño, 2026-11-28)

### Community 73 - "Recursos usados de la Creator Store"
Cohesion: 0.40
Nodes (4): Pulido visual final 2026-12-08 · [claude], Recursos anteriores (elegidos antes de esta revisión), Recursos usados de la Creator Store, Revisión visual 2026-12-08 · [claude]

### Community 75 - "review_body.luau"
Cohesion: 0.05
Nodes (30): Animations.Bind(), asset(), buildCaptured(), buildRaw(), captured(), liftAboveFloor(), plantJogging(), Sequences.Build() (+22 more)

### Community 78 - "BoxDrillsService.lua"
Cohesion: 0.37
Nodes (11): bonus(), Drills.Start(), notify(), resolveReturn(), reward(), setStreak(), setupBag(), setupRope() (+3 more)

### Community 79 - "ZoneBanner.client.lua"
Cohesion: 0.28
Nodes (7): fadeAll(), Kit.Hide(), Kit.Show(), remember(), show(), track(), watchGym()

### Community 84 - "NpcBrain.lua"
Cohesion: 0.33
Nodes (6): between(), Brain:block(), Brain:clamp(), Brain:dodge(), Brain.new(), Brain:Step()

### Community 104 - "BagService.lua"
Cohesion: 0.36
Nodes (5): Bag.Start(), impact(), notify(), reward(), setupPhysics()

### Community 105 - "LeaderboardService.lua"
Cohesion: 0.43
Nodes (6): buildBoard(), nameOf(), refreshBoard(), Service.Start(), Service.WriteScore(), writeScore()

## Knowledge Gaps
- **53 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Rig.AssemblePreview()` connect `review_body.luau` to `Appearance.client.lua`, `BoxerRig.lua`, `compare_heads.luau`?**
  _High betweenness centrality (0.018) - this node is a cross-community bridge._
- **Should `PlayerDataService.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.0951219512195122 - nodes in this community are weakly interconnected._
- **Why does `place()` connect `review_body.luau` to `FightService.lua`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Should `Estado actual del proyecto` be split into smaller, more focused modules?**
  _Cohesion score 0.08695652173913043 - nodes in this community are weakly interconnected._
- **Should `paint.py` be split into smaller, more focused modules?**
  _Cohesion score 0.0957983193277311 - nodes in this community are weakly interconnected._
- **Should `replicatedstorage_config_waitforchild` be split into smaller, more focused modules?**
  _Cohesion score 0.13450292397660818 - nodes in this community are weakly interconnected._
- **Should `Boxer.client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.06292966684294024 - nodes in this community are weakly interconnected._