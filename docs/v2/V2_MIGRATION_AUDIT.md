# Auditoría de migración v2

2026-11-11, Windows. V2-T01, D-085. Fuentes inspeccionadas: AGENTS/estado/roadmap/diseño/decisiones/aprobaciones, README, planes H9–H12 y arquitectura de encuentros/familias; código core, controller, runs, órganos, shop, persistencia, hub/mapa/escenario, recursos de mundo/casinos/órganos, export presets y runners. Los cierres H0–H11 son históricos; no se vuelven a aceptar ni se convierten planes en funcionalidades.

Git master, HEAD ab6689274ce94fdee742afd769fba91e12f262f4; sin remotos. Diff acumulado previo de H1–H12 preservado. Baseline antes de editar `.godot/v2-before.json`:694archivos/194UID. Godot4.7.2.stable.official.ed1daf0bf confirmado al importar. H12 sigue BLOCKED por plataformas; importación actual también informa Android build-tools ausente. No APK/AAB/IPA verificado ni móvil físico en esta auditoría.

| Sistema real / fuente | Clasificación | Compatibilidad y trabajo |
| --- | --- | --- |
| PlayingCard/Deck/Hand, scripts/core | REUTILIZAR | Identidades52, ases, mezcla con seed. Copiar cartas al entrar en autoridad para evitar alias. Un mazo común, sin mezclar a mitad de mano. |
| BlackjackEngine.compare_hands/payout | REUTILIZAR | S17/naturales/pagos heredados; SWITCH21 excluye natural inicial explícitamente. |
| BlackjackEngine de un jugador | CONSERVAR SOLO PARA CAMPAÑA | Un player_hand/balance y cierre al bust; no sirve duplicarlo para dos manos/banca. CompetitiveRound añade coordinación, reutiliza reglas. |
| RunEconomy/RunSession | CONSERVAR SOLO PARA CAMPAÑA | Reserva/topes, medias fichas, extracción y cuatro rivales; incompatibles con banca común sin tope APP-036. Duelo tiene su libro temporal, sin conversión persistente. |
| EncounterController/HandTransaction | REUTILIZAR / ADAPTAR | Patrón validar→liquidar→presentar, tokens y cola. Controller concreto ligado a run y un jugador permanece en clásicos. No conectarlo dos veces a misma banca. |
| PressureSystem/PhaseController/sets | CONSERVAR SOLO PARA CAMPAÑA | Siete familias y cola determinista existentes; no importar sus efectos automáticamente al duelo. |
| Bankruptcy/ForcedWager/PriceOfFreedom/Countdown/Dismantlement/LastOrgan/Collar | CONSERVAR SOLO PARA CAMPAÑA | Reglas, reloj/abandono y recibos aprobados se mantienen bajo encuentros clásicos APP-039. |
| Cuatro RunCasinoConfig y16rivales | ADAPTAR | Conservar IDs/salas/identidades/rutas/bonus. Añadir aprendizajes v2 con progreso independiente, sin recompensas nuevas. |
| WorldCatalog/Unlocks/Hub | ADAPTAR | Cinco destinos existentes y requisitos persistentes; nuevo acceso Duelo y tutoriales sin cambiar ownership. |
| WorldMapView ciudad | SUSTITUIR presentación | Mantener selección/confirmación y IDs; complejo industrial bajo, conexiones, paleta apagada, legibilidad táctil. |
| OrganInventory/Equipment/Replacement | REUTILIZAR | Identidades y básicos gratuitos sin habilidad. Solo ojo equipado en Duelo, paridad APP-040. |
| OrganWagerSystem | CONSERVAR SOLO PARA CAMPAÑA | PUSH50/50/cooldown por crupier y LastOrgan; Duelo usa contrato APP-037 separado, misma pérdida permanente de inventario. |
| OrganShop/pricing/catalog | REUTILIZAR | Compra permanente confirmada y recompra; las cartas usan presupuesto temporal separado, no moneda de campaña. |
| PlayerProfile/SaveCodec/SaveStore | ADAPTAR | v1–10 validados, estados de una sesión. Añadir envoltura versionada con sesión competitiva y migración explícita; commit único incluye pérdidas. No dos archivos independientes para órgano y duelo. |
| CasinoEnvironment/DealerVisual/SurgicalCamera | ADAPTAR | Geometría real, anatomía compartida, cámara fija/escenas base; terror industrial más definido sin renderer nuevo. |
| Atlas/cartas/órganos/audio | REUTILIZAR / ADAPTAR | Assets originales provisionales aceptados v1; no llamar FINAL ni inventar escucha móvil. |
| TableUI/GameController | CONSERVAR / ADAPTAR | Mantener ruta clásica; UI competitiva consume observación privada y misma autoridad offline, animaciones no pagan. |
| Pruebas H0–H12 / tools/validate_h12.py | REUTILIZAR | Regresión secuencial; ajustar expectativas solo si cambió contrato aprobado, registrar motivo. Perfiles aislados, nunca personal. |
| Presets Android/iOS, preflight | REUTILIZAR | Preparación existente; exportación/dispositivo sigue pendiente de entorno. No equivale a producto móvil publicado. |
| Dirección cyberpunk dominante | DEPRECAR para v2 | D-085 sustituye solo objetivo visual futuro; documentación/aceptaciones v1 LEGACY se conservan. |

## Conflictos resueltos y riesgos

APP-036 banca/terminales, APP-037 PUSH/cooldown, APP-038 efectos/defensas, APP-039 tutoriales/clásicos y APP-040 paridad aprobadas explícitamente. No queda bloqueo de diseño conocido para el prototipo. H12 móvil continúa externo.

Separar observaciones evita filtraciones por API de presentación, pero un proceso offline no es frontera de seguridad contra manipulación del dueño del equipo. Futuro servidor deberá ejecutar autoridad y filtrar DTO. Reproducción local no constituye PvP online. Migración debe preservar run activa: no iniciar duelo durante campaña activa. Campaña y duelo no pueden manipular simultáneamente inventario.

Auditoría identifica reutilización; pruebas nuevas se registran por unidad en VALIDATION. No se atribuyen al código nuevo los99651checks históricos de H12.
