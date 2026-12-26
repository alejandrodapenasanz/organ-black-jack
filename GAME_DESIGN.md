# Diseño de Organ Blackjack

**Estado vigente, 2026-11-06:** H0–H11 COMPLETED. H11 aceptado y cerrado APP-034/D-082; ocho tareas DONE. H12 BLOCKED por validación/plataformas, autorizado D-083. Los apartados de entregas anteriores conservan su contexto histórico; estado operativo en PROJECT_STATUS.


Actualización documental: 2026-10-24. Este documento contiene reglas y preguntas de diseño; el avance de implementación vive en [ROADMAP.md](ROADMAP.md) y la evidencia en [docs/VALIDATION.md](docs/VALIDATION.md).

## Significado de las etiquetas

`CONFIRMED` corresponde a una decisión `ACCEPTED`: regla aprobada por el usuario. `PROPOSED`: propuesta del usuario o del agente sin aprobar. `OPEN`: pregunta todavía pendiente, incluso si parte de su contenido ya está resuelta. `SUPERSEDED`: antecedente sustituido, sin vigencia. `IMPLEMENTED`: existe en el código. `VERIFIED`: comprobada en el alcance indicado. Aprobación, implementación y verificación son dimensiones distintas; una regla aprobada no acredita su ejecución; cada hito requiere autorización propia.

## Planificación vigente H7–H12 — D-058

H0–H9 COMPLETED. H7 World Hub aceptado APP-021/D-065, H8 Encounter Engine APP-023/D-068 y H9 familias APP-027/D-073. D-064 sustituye suspensión D-062. H10 Casino01 COMPLETED/APP-031 APPROVED/D-078; H11 World Expansion COMPLETED/APP-034 APPROVED/D-082; H12 pulido/móvil BLOCKED por plataformas; D-083. [Equivalencias](docs/ROADMAP_MIGRATION.md), [plan H7](docs/H7_PLAN.md), [contratos futuros](docs/ENCOUNTERS_PLAN.md).

## Visión y alcance

**CONFIRMED:** blackjack roguelike individual para Android/iOS, offline y sin multijugador. El jugador enfrenta crupieres, rivales y jefes. El objetivo visual es un entorno 3D con cámara sentada y movimientos controlados (D-046), estilo oscuro, industrial, grimdark, retro, low-poly y pixelado; las referencias de tono son Buckshot Roulette, Balatro y Warhammer 40,000: Boltgun, sin suponer reutilización de sus assets.

**IMPLEMENTED + VERIFIED, Windows:** lógica H0–H4 conservada; H5 sustituye la presentación visible por mundo 3D y HUD 2D, con verificación técnica V-025–035 y aceptación artística/cierre APP-016/D-053; blackjack H1, apuesta/consulta del ojo H2 e inventario/equipamiento/básicos/guardado local H3; catálogo/taller/tienda/créditos separados y migración H4, verificados V-020–023. H4 COMPLETED por aceptación APP-013/D-043, cierre documental V-024. H6 añade cuatro crupieres, reservas, extracción neta y oferta ×2, implementados/verificados V-037–040 y aceptados por APP-020/D-063; H7 añade mapa/taller/navegación/desbloqueos, verificados V-048 y aceptados por APP-021/D-065; Casino 01 y su personaje 3D propios implementados y aceptados en H5. H3 COMPLETED, aceptación/cierre APP-009/D-037; evidencia V-014–017. El prototipo se ejecuta localmente y no contiene servicios de red; esto no sustituye una exportación móvil probada.

## Dirección artística aprobada — H5 y continuidad H12

**CONFIRMED / ACCEPTED, D-038 y D-044–049; H5 COMPLETED por APP-016/D-053 tras refinamiento D-050 y correcciones D-051/D-052.** Primera transformación visual en H5, después de taller H4 y antes de runs H6. Mantener orientación vertical 1080×1920, mundo Godot 3D y cámara controlada conforme a D-046. Una captura o vídeo debe reconocerse como Organ Blackjack: grimdark, blackjack y apuestas de órganos, con personalidad propia.

- Buckshot Roulette inspira atmósfera/tensión/mesa; Warhammer 40K: Boltgun, estética grimdark/industrial/retro; Balatro, claridad/feedback/personalidad mecánica. Sin copiar sus recursos.
- Rediseñar mesa, luz/materiales/ambiente y crupier provisional con presencia; UI propia que sustituya botones/paneles genéricos y mantenga consistencia también en inventario H3/taller H4.
- Mejorar cartas, fichas y representación del órgano comprometido; reparto, victoria, derrota y pérdida de órganos. Feedback audiovisual provisional cuando aporte valor.
- Conservar blackjack, órganos, activación manual, mazo, pagos únicos, inventario/básicos, tienda y guardado. No cambiar mecánicas por estética ni implementar runs/economía H6 o progresión H11.
- Entregar un vertical slice reutilizable de calidad; no todos los personajes/escenarios/efectos finales. H12 agrupa ampliación de arte/animación/audio y verificación móvil/lanzamiento.

D-039 concreta además: 3D low-poly pixelado estilo PS1, cyberpunk decadente, crupieres humanos deformados y cibernéticos, identidad distinta por casino; Casino 01 ciberquirófano de implantes ilegales reconvertido en casino. El encargo posterior D-044 autoriza implementarla en H5; ver ART_DIRECTION.md.

Guía concreta H5 en ART_DIRECTION y assets/README; aceptación del resultado en APP-016/D-053 y docs/H5_CORRECTIONS. Q-H7-01 conserva las cuestiones de ampliación artística posterior. Dirección/numeración ya aprobadas. No existe H4.5; H0–H9 COMPLETED. La evolución H10 aprobada por APP-030 se concreta en docs/art/casino-01-art-direction.md; entrega aceptada APP-031/D-078, H11 COMPLETED/APP-034 APPROVED/D-082; H12 NOT_STARTED.

**Numeración histórica D-038, sustituida en planificación futura por D-058:** antiguo H5 → H6, H6 → H7, H7 → H8 (primera transformación adelantada al nuevo H5), H8 → H9. IDs previos de tareas/preguntas permanentes; su sección determina el hito actual. H5-T11–18 son nuevas sin reutilizar H5-T01–10. Historial sin reinterpretación. [Equivalencias y conflictos](docs/ROADMAP_MIGRATION.md).

## Reglas de la mesa actual

| ID de regla | Regla | Etiquetas y alcance |
| --- | --- | --- |
| G-BJ-01 | Baraja estándar de 52 cartas, mezcla al iniciar partida y reparto alternado jugador/crupier sin reposición. Dos cartas por participante; segunda del crupier oculta hasta su turno o resolución. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T01/02/04. |
| G-BJ-02 | Números con valor nominal; J/Q/K valen 10; ases 1 u 11. Natural solo con dos cartas. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T01. |
| G-BJ-03 | Pedir o plantarse. Crupier pide hasta 16 y se planta con 17 o más, también blando. Exceso del jugador pierde inmediatamente; exceso del crupier gana el jugador; igualdad empata. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T02. |
| G-BJ-04 | Ambos naturales empatan; solo natural del crupier pierde el jugador; natural del jugador vence a 21 no natural. Victoria 1:1 y natural 3:2. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T02/03. |
| G-BJ-05 | Prototipo H1: inicio 100 fichas; apuesta mínima 10, máxima 40, siempre asequible y par. Se compromete hasta liquidación; empate devuelve apuesta; contabilidad entera y sin saldo negativo. | CONFIRMED, IMPLEMENTED, VERIFIED para H1. Los pares concretan el requisito de pago exacto 3:2. No fija límites de todos los casinos. H1-T03. |
| G-BJ-06 | Sin split, double down ni insurance en el alcance actual. | CONFIRMED, IMPLEMENTED, VERIFIED como exclusión del prototipo. |
| G-BJ-07 | Mesa heredada H1: menos de 10 fichas tras resolver produce fin de partida. Nueva partida crea otro motor con 100 fichas y baraja nueva; no recupera la partida anterior. | Fin de partida: CONFIRMED, IMPLEMENTED, VERIFIED. Reinicio: IMPLEMENTED, VERIFIED; UX técnica de mesa heredada. Las runs usan mínimo aplicable y capital configurado G-ECO-01/05. |
| G-BJ-08 | Se conserva la baraja entre manos; con menos de 24 cartas antes de empezar una mano se crea y mezcla una baraja completa. Nunca se mezcla a mitad de mano. | IMPLEMENTED, VERIFIED. Reserva técnica del prototipo, D-002; no atribuir el umbral al usuario. |
| G-BJ-09 | Un 21 obtenido al pedir cede automáticamente el turno al crupier; no convierte un 21 de tres cartas en natural. | IMPLEMENTED, VERIFIED. Comportamiento actual a conservar salvo decisión de cambio. |

H1 no incluía créditos, tienda ni recuperación. Las mesas heredadas conservan sus reglas; en runs se aplican G-RUN/G-ECO y D-055–057. Las cifras del Casino 01 son PROVISIONAL autorizadas para H6, no balance definitivo de todos los casinos.

## Presentación y transición entre manos

| Regla | Etiquetas |
| --- | --- |
| Referencia vertical 1080 × 1920, controles grandes, crupier arriba y jugador abajo; Windows con ratón y adaptación a tamaños móviles. | CONFIRMED, IMPLEMENTED, VERIFIED en ventanas. Tacto y áreas seguras físicas pendientes en H12. |
| Mostrar WIN, LOSE, PUSH o BLACKJACK; beneficio neto animado, incluido 0 para empate; contador interpolado; colores distintos. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T06. |
| Saldo visual total incluye lo comprometido durante la mano. Beneficio neto = devolución/premio liquidado menos apuesta. El motor conserva su saldo disponible para validar apuestas. | IMPLEMENTED, VERIFIED. D-004; interpretación visual técnica, sin cambio económico. |
| Tras resultado, mantener cartas aproximadamente 1 s; recogerlas al centro, agrupar y desvanecer; mesa sin cartas al terminar; controles bloqueados durante la secuencia. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T06. |
| Tras recogida de una mano ordinaria, volver automáticamente a BETTING o GAME_OVER; H6 dirige además derrota de rival/run a su pantalla correspondiente. Conservar apuesta válida o ajustarla a una permitida. Solo Repartir inicia otra mano; no hay botón intermedio Siguiente mano. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T07, D-006. |
| Al vencer a los rivales 1, 2 y 3 aparece una pantalla Continuar / Extraer, distinta de terminar una mano. Vencer al jefe 4 termina la run y extrae automáticamente, sin otra opción Continuar. | CONFIRMED, IMPLEMENTED, VERIFIED V-038–040. D-011/018/020; H5-T04/05/06. Entrega aceptada APP-020/D-063. |

En el prototipo H1, con apuesta 20 y total anterior 100: victoria → neto +20, total 120; derrota → −20, total 80; empate → 0, total 100; natural → +30, total 130. La animación nunca liquida dinero por sí misma. H1 no modela capital del rival: no prueba todavía los límites de solvencia futuros de H6.

## Órganos en H2

**CONFIRMED, IMPLEMENTED, VERIFIED:** base V-010, aceptada en APP-004/D-028; corrección posterior H2-T07/D-029 permite apostar también después del reparto (V-012). D-025/026 y APP-003/D-027 sustituyen la conservación automática en empate de D-007/013. D-029 sustituye solo la limitación del compromiso al reparto; no cambia usos ni riesgos. H3 autorizado después en D-031, con inventario/equipo/guardado integrados y verificados V-014/015/016; aceptación final APP-009/D-037 recibida.

| Regla | Comportamiento vigente |
| --- | --- |
| Selección previa opcional | Cero o un órgano disponible por mano. Apostar ojo / Retirar ojo en BETTING; Repartir confirma junto a las fichas. Es válido repartir sin órgano y decidir después, o reservarlo durante toda la mano. |
| Apuesta durante el turno | Con cartas repartidas, PLAYER_TURN libre y ningún órgano comprometido, Apostar ojo compromete inmediatamente la unidad disponible. También después de Pedir si el turno continúa y terminó la animación. No retira fichas, no extrae cartas ni activa la habilidad. D-029. |
| Compromiso irreversible | Una vez apostado, no retirar, sustituir ni añadir otro órgano en esa mano. Cooldown y pérdida impiden apostarlo; reparto, animaciones, turno del crupier, resolución y GAME_OVER bloquean la acción. Selección previa, compromiso durante turno y consulta son acciones distintas. |
| Habilidad del ojo | Una consulta manual por mano, sin coste extra, solo en PLAYER_TURN con acciones libres. Muestra la siguiente carta real sin extraerla ni reordenar. Pedir entrega esa carta si ninguna acción legítima ha consumido antes. La vista se limpia al pedir/plantarse para no anunciar una carta antigua como siguiente. |
| Victoria, incluido natural | Conservar la unidad, cooldown durante todo el enfrentamiento actual. Cambiar al siguiente crupier la vuelve disponible. No depende de manos ni tiempo. |
| Derrota, incluido natural del crupier | Eliminar la unidad del inventario de la partida; cambiar de crupier o empezar otra mano no la recupera. |
| PUSH, incluidos ambos naturales | Fichas: devolver apuesta, neto 0. Órgano: un sorteo independiente del mazo, probabilidad favorable configurable inicialmente 0.5. Favorable: misma unidad disponible inmediatamente, sin cooldown. Desfavorable: pérdida/eliminación. Sin órgano no hay sorteo. |
| No activar / no tener oportunidad | Un órgano comprometido sigue en riesgo aunque nunca se consulte o la mano acabe al repartir. Un natural inmediato no abre turno para apostar después: solo afecta al órgano si se comprometió previamente. Sin compromiso, permanece intacto y no hay sorteo. APP-003 y D-029. |
| Entre manos | Tras animaciones, BETTING o GAME_OVER como H1; importe de fichas conservado/ajustado. Órgano deseleccionado: volver a arriesgarlo exige otra acción explícita antes del reparto o durante el turno. Nunca reparto automático. |
| Propiedad del ojo, actualizada por H3 | Solo el primer perfil recibe un ojo especial. Tras pérdida se continúa sin él; manos, crupieres, Nueva partida y cerrar/reabrir no lo reponen. H3 conserva propiedad/equipo y permite solicitar básicos sin habilidades. El reinicio que concedía otro ojo era provisional en H2 y queda sustituido por APP-007/008. H4 permite comprar otra unidad según D-040–042. |
| Contexto de crupier | ID independiente del número de mano. En runs, avanzar al siguiente rival o finalizar libera cooldowns sin restaurar pérdidas. El botón DEV histórico permanece solo en demos anteriores; está desactivado en F5. |

`OrganDefinition` separa tipo/efecto/presentación y rareza (ojo COMMON desde D-040; era UNSPECIFIED en H2) de `OrganInstance`, con ID único. `OrganInventory` no reutiliza IDs al eliminar; H3 los persiste junto al contador. Estados AVAILABLE/COMMITTED/COOLDOWN/LOST; selección y uso por mano pertenecen a los sistemas de apuesta/habilidad. La UI consume el resultado liquidado; no modifica dinero ni mazo.

**Flujo de referencia que debe conservarse:** Repartir sin seleccionar órgano → observar cartas → Apostar ojo → Consultar → decidir Pedir o Plantarse. Consultar requiere otro clic; apostar ya pone el ojo en riesgo aunque se decida no consultar. Si primero se pide carta y el turno continúa, también se puede apostar entonces. Las pruebas H2-T07 en `run_organ_tests.gd` y los cinco escenarios `late-*` de `check_organs.gd` protegen este comportamiento; no volver a restringir todo el compromiso a BETTING.

## Mecánicas por hito y alcance

| Mecánica | Alcance confirmado | Hitos |
| --- | --- | --- |
| Inventario y equipamiento | IMPLEMENTED/VERIFIED, aceptación final APP-009/D-037 recibida: órganos poseídos/equipados, persistencia y reemplazos básicos gratuitos sin habilidades ni restauración del especial. D-030/033–036, V-014/015/016. | H3 |
| Taller, tienda y catálogo | IMPLEMENTED/VERIFIED V-020/021: acceso provisional BETTING/GAME_OVER sin selección; COMMON/RARE conocidos/desbloqueados, descuento 25%; ojo base 100 → 75 créditos; UNIQUE fuera de tienda. Básicos gratuitos D-030. D-040–042 concretan H4; acceso fuera de run añadido por H6, D-056. | H4 |
| Runs y extracción | Cuatro rivales, saldo propio y capital inicial progresivo, jugador conserva fichas al continuar. Tras 1–3: Continuar / Extraer; jefe 4: extracción automática y fin. Derrotar rival exige saldo cero. D-011/018/019/020. | H6 |
| Riesgo ×2 | Beneficio en fichas de una mano ganadora, pagado inmediatamente desde el saldo del crupier y limitado por este. D-021/057; condiciones APP-019 implementadas y verificadas V-038–040. | H6, sin adelantar a H2 |
| Progresión y recompensas | Progresión permanente entre casinos; COMMON por progresión, RARE por recompensas y UNIQUE asociado a jefes, sin garantizar un UNIQUE por jefe. D-012. | H11 |
| Transformación visual | IMPLEMENTED, verificación V-025–027: Casino 01 y cirujano 3D, cámara controlada/reducible, cartas/fichas/órganos físicos, HUD, taller/catálogo y audio propio. D-044–049; entrega artística aceptada y hito cerrado APP-016/D-053. | H5 |
| Ampliación artística y distribución | Ampliar arte, personajes, animaciones/audio/pulido sobre H5; después optimización/pruebas móviles/lanzamiento. | H12 |

El ojo usa `peek_next_card()`. `reveal_dealer_card()` y `replace_player_card()` permanecen accesos técnicos sin habilidades asociadas. La sustitución aún no define origen/descarte ni reglas; Q-H2-03 permanece condicional y fuera del ojo.

## Sustituciones orgánicas básicas — H3

**CONFIRMED / ACCEPTED, D-030.** La gratuidad y la ausencia de habilidades especiales están aprobadas expresamente y no deben volver a preguntarse. La lógica de reemplazo está implementada y verificada en V-014/016; aceptación y cierre H3 APP-009/D-037 recibidos. El registro de D-030 no inició H3; el encargo posterior D-031 sí autoriza H3, sin adelantar el taller completo H4.

1. Perder un órgano especial elimina esa unidad del inventario; no queda recuperable mediante el reemplazo gratuito.
2. El jugador podrá obtener gratuitamente en el taller un órgano básico del mismo tipo corporal: un ojo reemplaza un ojo.
3. El órgano básico no tiene ninguna habilidad especial. No hereda el efecto del especial perdido ni lo restaura.
4. Para recuperar la habilidad hay que conseguir o comprar otro ejemplar especial, respetando las reglas de adquisición/categoría existentes. No se habilita recompra normal de UNIQUE.
5. El reemplazo gratuito evita que la pérdida de partes corporales bloquee al jugador. Esto no fija entrega inmediata, equipamiento automático ni el momento de acceso al taller.
6. H3 prepara e implementa la lógica de reemplazo y su integración con inventario/equipamiento; H4 implementa el taller completo y la tienda. H3 debe poder probar la lógica sin construir toda la tienda.

**Ejemplo aprobado:** pierdes el ojo cibernético → esa unidad desaparece del inventario → puedes obtener gratis un ojo orgánico normal en el taller → el ojo normal no permite consultar la siguiente carta → para volver a usar la habilidad necesitas otro ojo cibernético. Obtener el básico no resucita ni convierte la unidad especial perdida.

**CONFIRMED, APP-006/D-033:** básicos no apostables. Solicitud manual en BETTING o GAME_OVER sin animación y con espacio compatible vacío; se equipa la unidad básica. Máximo una del tipo poseída contando almacenadas, sin reservas extra: si existe, reutilizarla; repetir con espacio ocupado no concede nada. La acción provisional H3 permite obtenerla entre manos del mismo crupier. Gratuidad/ausencia de habilidades siguen D-030. **H4 confirmado APP-011/D-041:** acceso al taller/tienda entre manos y GAME_OVER sin selección; implementación V-021. **CONFIRMED H6, D-056:** taller desde inicio y resumen de run, sin alterar acceso libre entre manos. Anatomía/cambios de equipo confirmados por APP-008.

**Criterios aceptados de H3-T04/H3-T07:** comprobar eliminación del especial, reemplazo del mismo tipo corporal con coste cero, ausencia de habilidades, no restauración de su identidad/efecto y necesidad de otro especial para recuperar la habilidad. V-014/016 cubren estos criterios técnicos; aceptación H3-T07 recibida en APP-009. La eliminación conserva el contrato H2.

## Inventario, equipamiento y persistencia H3 — alcance autorizado

**CONFIRMED, D-031/035/036; modelos e integración implementados y verificados V-014/015/016; aceptación final APP-009/D-037 recibida.** Inventario autoritativo independiente de la UI, múltiples instancias identificables (incluido el mismo tipo), definición separada de unidad, disponibilidad/equipamiento coherentes y eventos de actualización. Varios órganos equipados simultáneamente por espacios compatibles; rechazar incompatibles y la misma instancia en dos espacios. Elegir uno por mano para comprometer y usar: equipamiento múltiple no permite un segundo compromiso. Pérdida elimina propiedad y equipo; mesa usa los datos reales. APP-008 confirma cinco espacios, cambios entre manos/GAME_OVER sin selección, sustitución almacena y desequipar conserva cooldown; no hay habilidades nuevas: solo ojo especial y reemplazo básico.

**Persistencia requerida y aprobada, APP-007/D-034:** guardar y cargar propiedad/IDs/equipo en formato local versionado, separado de compromisos/cooldowns/contexto temporal. Perfil único y autoguardado por mutación; reanudar mesa actual con mano/mazo/fichas, compromiso/cooldown/uso/resultado conservados. Cerrar no penaliza, libera cooldown ni sortea/paga de nuevo. Nueva partida tras GAME_OVER conserva propiedad/pérdidas, inicia otro encuentro y no regala otro especial. Archivo ausente crea perfil inicial según dotación aprobada APP-008: un ojo cibernético equipado y otros espacios vacíos; inválido se preserva con recuperación explícita sin regalos ni restauración silenciosa. Codec/almacenamiento y mesa integrados; verificación técnica V-015/016, incluida continuidad en procesos separados.

**UX requerida:** vista vertical 1080 × 1920 reutilizable sobre la mesa, inventario real, espacios ocupados, selección/descripción/habilidad/estado y acciones permitidas; distinguir básicos/especiales, cooldown y pérdida. H3 no añadió tienda; H4 añade navegación funcional de taller/tienda, con acceso provisional D-041.

| Decisión H3 | Registro | Estado |
| --- | --- | --- |
| Espacios/capacidad, quién puede apostarse, equipar/desequipar/sustituir y dotación del perfil | APP-008 / D-036, [docs/APPROVALS.md](docs/APPROVALS.md); APP-005 rechazada, equipo múltiple confirmado D-035 | ACCEPTED; IMPLEMENTED/VERIFIED, V-014/016. |
| Entrega básica, reservas, destino, momento provisional y apuesta del básico | APP-006 / D-033; gratuidad/habilidades D-030 | ACCEPTED; IMPLEMENTED/VERIFIED, V-014/015/016. |
| Guardado automático, perfiles, reanudación/compromisos/cooldown, reinicio y datos inválidos | APP-007 / D-034 | ACCEPTED; IMPLEMENTED/VERIFIED, V-014/015/016. |

Plan, componentes y matriz H3-01–24 en [docs/H3_PLAN.md](docs/H3_PLAN.md). H3-T06 cubre UX/UI; pruebas/recuperación/cierre que antes agrupaba pasan al nuevo H3-T07 por el encargo. H4 fue autorizado después por D-039 y cerrado por APP-013/D-043; H5 cerrado por APP-016/D-053 y H6 autorizado por D-054. H7 integrado por D-064 y cerrado por APP-021/D-065; H8 COMPLETED,APP-023 APPROVED/D-068; H9–H12 sin iniciar. La consulta del ojo conserva PLAYER_TURN libre, incluida consulta con 15; apostar antes de repartir nunca fue consultar automáticamente.

## Contratos confirmados para órganos y runs

Las reglas de runs están **CONFIRMED, IMPLEMENTED y VERIFIED V-037–040**; categorías/comercio H4 implementados y verificados V-020/021, sin recompensas H11. La apuesta y acción del ojo se describen en H2 arriba. D-011–D-014 proceden de aprobación del 2026-10-18; D-025–D-027 concretan después H2 y D-029 amplía el momento de compromiso. D-057 añade únicamente el bloqueo durante la decisión ×2 y su robo obligatorio.

- **D-011, estructura de run:** exactamente cuatro enfrentamientos: crupier 1 → crupier 2 → crupier 3 → jefe 4. Extraer tras vencer a 1, 2 o 3 termina antes el recorrido. D-018–D-020 concretan después derrota por saldo cero, continuidad de fichas y extracción automática final. Siguen pendientes capitales exactos, manos, recompensas, dificultad, reglas especiales y presentación; no se inventan condiciones de victoria adicionales.
- **D-025, compromiso del órgano:** reemplaza D-013; cero o uno disponible, sin sustitución durante la mano, fichas separadas, victoria/cooldown, derrota/pérdida y PUSH/sorteo 50/50. Equipamiento completo sigue en H3.
- **D-014, acción de habilidad:** manual solo en turno propio con órgano comprometido y acciones libres. Para el ojo, D-026/027 fijan una consulta, sin coste extra, y riesgo incluso sin activación; los límites de otras habilidades futuras no se deducen de este caso.

**D-012, categorías y recompra:**

| Categoría | Descubrimiento / obtención | Recompra |
| --- | --- | --- |
| COMMON | Tipos comunes descubiertos mediante progresión. | Descubiertos y desbloqueados: descuento configurable 25%, D-040. No exige compra o pérdida previa; precio entero hacia arriba, mínimo 1. |
| RARE | Órganos raros obtenidos mediante recompensas. | Descubiertos y desbloqueados: descuento configurable 25%, D-040. No exige compra o pérdida previa; precio entero hacia arriba, mínimo 1. |
| UNIQUE | Órganos únicos asociados a jefes; obtención o recuperación por reglas especiales pendientes. | No pueden recomprarse normalmente en la tienda. No se define una excepción concreta. |

D-040 aprueba ojo COMMON base 100 y descuento 25% (precio efectivo 75); no fija precios de futuros especiales ni probabilidades, crafting o garantía de que cada jefe entregue un UNIQUE. Las siguientes situaciones son distintas; el diseño no presupone transiciones automáticas entre ellas:

| Concepto | Significado que debe conservarse en los contratos H2–H6 y futura progresión H11 |
| --- | --- |
| Descubrir un tipo | Registrar que se conoce ese tipo en la progresión/catálogo. |
| Desbloquear su compra | Autorizar su adquisición según categoría y reglas comerciales; descubrir no equivale por sí solo a poseer o equipar. |
| Poseer una unidad | Tener una instancia identificable en el inventario; conocer el tipo no concede automáticamente una unidad. |
| Equipar una unidad | Asignar una unidad poseída a un espacio compatible según APP-008; reglas H3 implementadas y verificadas. |
| Perder una unidad | Retirar esa instancia y su equipo; conservar descubrimiento/desbloqueo y contar la pérdida. D-042. |

## Taller, catálogo y créditos H4 — estado actual

**CONFIRMED D-040–042 / IMPLEMENTED + VERIFIED V-020–023; H4 COMPLETED, aceptación/cierre APP-013/D-043 recibidos.**

- Taller sobre inventario existente y catálogo/tienda separados; comparten PlayerProfile. Tipos del catálogo no son unidades poseídas.
- BETTING y GAME_OVER, sin animación, selección ni compromiso; durante PLAYER_TURN solo consulta del inventario. Compra una unidad almacenada mediante selección y confirmación; otra compra exige selección nueva, con stock ilimitado.
- Solo ojo cibernético especial real: COMMON, precio base 100, descuento configurable 25% al estar descubierto/desbloqueado, precio final 75. También aplica a RARE elegibles; UNIQUE/exclusivos bloqueados. No hay contenido jugable RARE/UNIQUE inventado, solo fixtures en pruebas.
- Créditos permanentes separados de fichas; perfil nuevo 0. H6 obtiene créditos mediante extracción neta a esta misma billetera; H4 por sí solo no los generaba. Nuevo juego conserva créditos y compras. No hay venta/crafting.
- Descubrir y desbloquear son operaciones diferentes; descubrir no concede propiedad ni compra. Pérdidas conservan descubrimiento/desbloqueo y registro. Ojo inicial conocido/desbloqueado; básicos conocidos al solicitarlos, gratuitos y sin habilidad como H3.
- Guardado v2 añade créditos y registro de catálogo (descubierto, desbloqueado, compras, pérdidas) al mismo perfil. Migración v1 validada conserva todo el estado anterior y copia original; reconoce solo tipos poseídos/último órgano, desbloquea ojo si conocido, 0 créditos/compras, solo última pérdida observable.
- Controles DEV de créditos (+300), descubrimiento y desbloqueo requieren debug, habilitación explícita y perfil aislado. Verificados en integración y demo F6 de nueve casos tests/shop_review.tscn; guía docs/H4_REVIEW.md. No aparecen en la partida normal.
- La compra/equipo/básico no modifica el mazo ni reglas H1/H2: un órgano por mano, apuesta tardía, consulta manual real, pérdida/cooldown/PUSH independientes de créditos.

## Enfrentamientos y economía confirmados para H6

**CONFIRMED / ACCEPTED, IMPLEMENTED + VERIFIED V-037–040:** D-018–021 y D-055–057. H6 cerrado por aceptación APP-020/D-063. H0–H5 mantienen sus cierres; estas reglas se aplican a runs y no reinterpretan partidas heredadas.

| ID | Regla confirmada | Referencia |
| --- | --- | --- |
| G-RUN-01 | Cada rival tiene saldo propio y los posteriores comienzan con más fichas que los anteriores, con cifras definitivas pendientes y balance PROVISIONAL autorizado. El jugador mantiene todas sus fichas al avanzar. | D-018; H5-T02/03/04. |
| G-RUN-02 | Las fichas son apuesta, resistencia económica del crupier y capital temporal del jugador; no hay barra de HP independiente. Rival derrotado solo con saldo exactamente cero, nunca por estar bajo el mínimo. | D-018/019; H5-T02/08. |
| G-RUN-03 | Tras vencer a 1–3: CONTINUAR conserva fichas y prepara al siguiente, EXTRAER abandona la run y liquida. Vencer al jefe 4 termina y extrae automáticamente; no hay quinto encuentro ni otra continuidad. | D-011/018/020; H5-T04/05/06. |
| G-ECO-01 | Capital inicial fijo por casino; Casino 01 provisional 100. No se compra con créditos permanentes sin un cambio posterior expresamente aprobado. | D-020; H5-T01; H6-T02. |
| G-ECO-02 | Apuesta efectiva limitada por capital disponible de ambos; sin negativos o compromisos imposibles. Mínimo/máximo definitivos pendientes; Casino 01 provisional 10–40, paso 2, configurables. | D-019; H5-T01/08. |
| G-ECO-03 | Una mano transfiere fichas entre participantes sin crearlas. Victoria normal nominal 1:1; natural nominal 3:2; empate neto cero; derrota pierde la apuesta. Beneficio efectivo ganador limitado por el saldo pagable del crupier. | D-019; H5-T08. |
| G-ECO-04 | Si el crupier tiene saldo positivo inferior al mínimo, la próxima apuesta es obligatoriamente todo su saldo restante; el jugador no puede elegir otra cantidad. Excepción explícita al mínimo, no derrota del crupier. | D-019; H5-T08. |
| G-ECO-05 | El jugador pierde la run si no cubre el mínimo aplicable; no tiene última mano all-in. Comprobar solo después de liquidación completa y animaciones de resolución terminadas, nunca durante reparto, turnos o animaciones pendientes. | D-019; H5-T02/04/08. |
| G-ECO-06 | Fichas temporales: apostar, ganar/perder y avanzar; conservadas entre los cuatro rivales, perdidas al fracasar. Créditos permanentes: progresión/adquisición de órganos; los ya obtenidos no se pierden al fracasar una run. | D-020; H5-T06, H3-T05, H4. |
| G-ECO-07 | Extracción ordinaria convierte solo ganancias netas positivas respecto al capital inicial; tasa provisional de 2 fichas por crédito, redondeando hacia abajo una vez. La extracción automática del jefe utiliza la misma base. | D-020; H5-T06. |

Fórmula conceptual de extracción:

```text
GANANCIA_NETA = max(0, FICHAS_FINALES - FICHAS_INICIALES)
CREDITOS_OBTENIDOS = floor(GANANCIA_NETA × numerador / denominador)
```

D-055 aprueba medias fichas mediante enteros internos (2 unidades = 1 ficha), comprometer la apuesta del jugador y debitar reserva rival solo al liquidar el beneficio real. Créditos enteros, floor una vez al extraer y sin fracciones acumuladas. El retorno de la apuesta propia no es beneficio. Conservación por mano: disponible del jugador + compromiso + reserva rival permanece constante. Incorporar capital del siguiente rival no concede fichas al jugador. Configuración provisional: 100 iniciales; rivales 40/60/100/150; conversión 1/2. Al iniciar run se congela esta configuración para reanudarla sin cambios.

**Ejemplo confirmado de mínimo excepcional:** mínimo 10, jugador 100, crupier 6; apuesta obligatoria 6, sin alternativa en el selector. Saldos comparados antes del compromiso y después de liquidar:

| Resultado | Jugador final | Crupier final | Consecuencia |
| --- | ---: | ---: | --- |
| Victoria normal del jugador | 106 | 0 | Crupier derrotado. |
| Victoria del crupier | 94 | 12 | Continúa el enfrentamiento. |
| Empate | 100 | 6 | Continúa; neto cero. |

Si el jugador no puede financiar el mínimo aplicable, no se inventa una apuesta menor ni all-in suyo. D-055 establece mínimo aplicable = min(mínimo normal, reserva rival positiva). Rival 3/jugador 5/mínimo 10 permite apuesta obligatoria 3; jugador 2 no puede financiarla. Reserva cero tiene prioridad de victoria antes de comparar mínimo; continuar puede perder si no se financia el siguiente. Capital inicial bajo mínimo se rechaza al validar configuración.

**Ejemplo confirmado de natural y solvencia:** apuesta 20, nominal 30, crupier disponible 25: beneficio efectivo 25, crupier final 0. No se crean las 5 fichas que faltan. D-055 conserva 3:2 exacto: apuesta 11 → beneficio 16,5 con reserva suficiente; si reserva es 12, beneficio 12. Una apuesta residual de media ficha queda limitada a esa reserva, sin crear cuartos de ficha.

## Riesgo ×2: regla vigente, propuestas y límites

**CONFIRMED / ACCEPTED, D-021/057; IMPLEMENTED + VERIFIED V-038–040:** el ×2 multiplica exclusivamente el beneficio en fichas de una mano ganadora con oferta aceptada y condiciones cumplidas. Se transfiere del crupier al jugador inmediatamente al liquidar esa mano, afectando a la resistencia del rival. No se calcula otro pago dentro de una animación ni al extraer.

```text
VICTORIA_NORMAL: BENEFICIO_NOMINAL = APUESTA × 1
VICTORIA_NORMAL_CON_OFERTA_X2_CUMPLIDA: BENEFICIO_NOMINAL = APUESTA × 2
BENEFICIO_EFECTIVO = min(BENEFICIO_NOMINAL, SALDO_DISPONIBLE_CRUPIER)
CAMBIO_JUGADOR = +BENEFICIO_EFECTIVO
CAMBIO_CRUPIER = -BENEFICIO_EFECTIVO
```

El beneficio excluye la devolución de la propia apuesta. El ×2 **no concede créditos permanentes directamente**, no multiplica el total de ganancias de run, no crea fichas y no deja bonus diferidos de extracción. Las fichas ganadas forman parte del saldo final ordinario al calcular extracción neta, sin aplicar allí otro ×2.

| Caso confirmado | Jugador antes | Crupier antes | Apuesta | Beneficio nominal | Beneficio efectivo | Jugador final | Crupier final |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Victoria normal | 100 | 60 | 20 | 20 | 20 | 120 | 40 |
| Victoria normal con ×2 cumplido | 100 | 60 | 20 | 40 | 40 | 140 | 20 |
| Victoria normal con ×2 y capital limitado | 100 | 30 | 20 | 40 | 30 | 130 | 0 |

**SUPERSEDED, D-017 → D-021:** el antecedente de ×2 en créditos permanentes, cobro inmediato y conservación tras perder la run queda únicamente histórico. No se encontró un registro local previo; D-017 se reconstruye desde la descripción explícita del usuario, sin inventar fecha o ID originales. La conservación general de créditos ya obtenidos sigue vigente por D-020 y no reactiva esa bonificación.

**CONFIRMED, APP-019/D-057; D-022 SUPERSEDED:** primera llegada a PLAYER_TURN libre con total 15–19 duro o blando, una evaluación por mano y probabilidad configurable provisional 25% mediante RNG independiente. No inspecciona cartas ocultas/siguientes ni calcula un 45% de carta favorable. Oferta/decisión y estado RNG persisten.

Aceptar roba inmediatamente una carta real antes de permitir cualquier otra acción. Después, turno normal si no hay bust/21. Rechazar no roba ni penaliza y no vuelve a ofrecerse en esa mano. Solo victoria final ordinaria paga ×2 limitado; derrota cuesta apuesta normal y PUSH devuelve apuesta, neto 0. Naturales no abren oferta y conservan 3:2; 21 de tres o más cartas puede ganar con ×2. El ojo puede usarse fuera de la operación aceptar→robar, sin consumir la carta consultada. Órganos conservan pérdida/cooldown/PUSH 50/50. No hay otros multiplicadores aprobados.

## Flujo H6 y migración

Perfil nuevo: inicio/taller → iniciar run → breve introducción → apuestas. Cada mano liquida una vez, guarda, muestra resultado y recoge; solo después se decide siguiente mano, elección tras rival o fin. No reparto automático. Victoria del jefe extrae automáticamente; derrota conserva créditos previos y pérdidas reales. Resumen muestra capital inicial/final, neto, créditos obtenidos, rivales vencidos y órganos perdidos. Nueva run usa capital configurado y no entrega otro órgano.

SaveCodec v3 conserva perfil y sesión junto con run, configuración, reserva, oferta/robo y recibos. Mesas v1/v2 se restauran como LEGACY, con copia previa: INICIAR RUN… entre manos/GAME OVER requiere confirmar abandonar fichas antiguas sin convertirlas. No inventa capital inicial/reserva del pasado. Reintentar un guardado fallido escribe la operación ya calculada, sin repetirla. V-039/040 incluye cierres y cuatro procesos separados.

## Propuesta de cerebro cibernético

**PROPOSED, D-023:** habilidad para mostrar estimaciones de victoria, derrota y empate, comparar acciones y recomendar pedir/plantarse, preferentemente por valor esperado. Es futura y no forma parte de H2: el primer órgano aprobado es el ojo D-026, que sustituye D-009.

Algoritmo, usos, frecuencia de actualización, información disponible, comportamiento de la recomendación, presentación y coste siguen OPEN. No se presupone acceso a cartas ocultas, al orden del mazo ni actualización continua automática. Si se aprueba una habilidad así, debe cumplir D-025/014: máximo un órgano apostado opcional y activación manual durante el turno del jugador. Q-H2-04 recoge las preguntas; no se amplía ahora H2 con su implementación.

## Contratos vigentes y planificación futura

- H2–H4: inventario autoritativo, cinco espacios, un órgano por mano, básicos gratuitos y tienda compartida se conservan. H6 usa el mismo perfil, identidad y resolución; no hay inventario o créditos paralelos.
- H6: economía exacta, contexto de run, migración y riesgo resueltos por APP-017/018/019; implementación/verificación V-037–040. Balance definitivo sigue OPEN, con valores PROVISIONAL autorizados. APP-020 solicita aceptación de la entrega, no otra aprobación de estas reglas.
- H7: mapa/desbloqueos D-059/064 implementados/verificados V-048; entrega aceptada APP-021/D-065. H11: fuentes/cantidades de recompensas y entrega de nuevos órganos pendientes, no implementadas.
- H8/H9: motor de encuentros y modos futuros; H10 concreta rivales. H12: ampliación artística y validación/distribución móvil futuras. H5 aceptado; la prueba de ventanas Windows no equivale a dispositivo físico.

## Versionado autorizado, fuera del gameplay

**CONFIRMED, D-015; ampliado por D-091/APP-041:** Git local y primer commit estable autorizados originalmente en D-015. El encargo del 2026-12-26 autoriza INF-T01: commit del estado actual, repositorio público `alejandrodapenasanz/organ-black-jack`, remote y push. No añade automatizaciones, publicación en tiendas ni cierre de hitos. El estado real de ejecución está en PROJECT_STATUS y [el registro de GitHub](docs/GITHUB_UPLOAD.md).

## Preguntas de producto y resolución

No hay respuestas implícitas. Hay **26 preguntas**: **14 RESUELTAS** y **12 OPEN**. La tabla identifica el alcance parcial de cada cuestión futura; H10 resuelto por D-074–077. Los IDs se conservan; no reabrir aprobaciones respondidas.

| ID | Pregunta y alternativas relevantes | Tareas afectadas |
| --- | --- | --- |
| Q-H1-01 | RESUELTA el 2026-10-18: usuario acepta pulido/flujo y aprueba cierre H1; H2 sigue sin iniciar. Véase D-010. | H1-T06/07/08. |
| Q-H2-01 | RESUELTA para H2 el 2026-10-19: ojo cibernético D-026, manual en turno propio D-014, una consulta sin coste extra D-027/APP-003. Otras habilidades no reciben reglas implícitas. | H2-T01/02/04. |
| Q-H2-02 | RESUELTA para H2 el 2026-10-19: D-025/027/029, selección opcional previa o primer compromiso durante PLAYER_TURN; deselección entre manos, cooldown por crupier/victoria, pérdida/derrota, PUSH 50/50, riesgo sin activar/naturales y continuidad sin órgano tras pérdida. | H2-T01/03/05/07. |
| Q-H2-03 | OPEN, condicional: origen/descarte de carta sustituida e interacción con natural si se elige esa habilidad. No bloquea habilidades de lectura. | H2-T04. |
| Q-H2-04 | OPEN, PARCIALMENTE RESUELTA: cerebro D-023 es futuro, no el primer órgano ni parte de H2. Pendientes algoritmo, información, usos, actualización, recomendación/valor esperado, presentación y coste, si se autoriza después. | Alcance posterior por autorizar; no bloquea H2. |
| Q-H3-01 | RESUELTA para H3: APP-006/008; básicos gratuitos no apostables, entrega provisional, cinco espacios/equipo múltiple, elegibilidad, cambios, capacidad y dotación. Acceso definitivo al taller sigue Q-H4-01. | H3-T01–H3-T04/06/07; H4-T01/04. |
| Q-H3-02 | RESUELTA para H3 el 2026-10-19: APP-007/D-034, perfil único, autoguardado por mutación, reanudar mesa con compromiso/cooldown/uso y resultado, sin pérdidas adicionales ni regalos al reiniciar; datos inválidos preservados con recuperación explícita. No define runs completas H6; dotación inicial aprobada APP-008. | H3-T01/05/07; H5-T01/06. |
| Q-H4-01 | OPEN, PARCIALMENTE RESUELTA: APP-010–012 resuelven H4; D-056 añade taller fuera de run y H6 extracción como fuente de créditos. Pendientes solo precios/desbloqueos/fuentes de especiales futuros H11; no bloquea H6. | H4-T01–H4-T04; H3-T04; H5-T01. |
| Q-H5-01 | OPEN, PARCIALMENTE RESUELTA: H6 implementa cuatro rivales, capital progresivo provisional, derrota a cero/mínimo y cierres tras animación. No hay límite de manos ni reglas especiales inventadas. Dificultad definitiva, recompensas y reglas futuras quedan para autorización posterior. | H5-T01–H5-T05. |
| Q-H5-02 | OPEN, PARCIALMENTE RESUELTA: extracción neta positiva, créditos enteros y redondeo único D-055; tasa provisional 2 fichas por crédito implementada. Solo balance/tasa definitivos pendientes, sin bloquear H6. | H5-T01/06; H4-T01. |
| Q-H5-03 | OPEN: balance definitivo por casino; D-054 autoriza PROVISIONAL 100 iniciales, rivales 40/60/100/150, apuesta 10–40 paso 2 y frecuencia ×2 25%. Centralizado y validado, no se presenta como balance final. | H5-T01/03/08; H6-T02. |
| Q-H5-04 | RESUELTA, APP-017/D-055: medias fichas exactas, natural 3:2 limitado por reserva; créditos enteros con floor una vez al extraer y sin fracción acumulada. V-038–040. | H5-T01/06/08. |
| Q-H5-05 | RESUELTA, APP-017/D-055: compromiso separado, reserva debitada al resolver; mínimo aplicable con prioridad residual, victoria a cero antes de mínimo y capital inicial inválido rechazado. Sin all-in del jugador. V-038–040. | H5-T01/02/04/08. |
| Q-H5-06 | RESUELTA: presentación de reserva/saldos/apuestas/recibos aceptada APP-020/D-063, 2026-10-24. | H5-T02/04/05/08. |
| Q-H5-07 | RESUELTA para H6, APP-019/D-057: primera llegada libre a 15–19, una evaluación/oferta por mano, RNG independiente y frecuencia configurable provisional 25%; rechazo gratis. No calcula 45% de carta favorable. V-038–040. | H5-T09/10. |
| Q-H5-08 | RESUELTA, APP-019/D-057: aceptar obliga a robar una carta real; solo ganar ordinariamente paga ×2 con cap; derrota pierde apuesta normal y PUSH neto 0. V-038–040. | H5-T09/10/07. |
| Q-H5-09 | RESUELTA para H6, APP-019/D-057: naturales sin oferta conservan 3:2; órganos mantienen reglas y ojo fuera de aceptar→robo. Otros multiplicadores requieren autorización futura. V-038–040. | H5-T09/10/07. |
| Q-H6-01 | OPEN, PARCIALMENTE RESUELTA: categorías H4 conservadas. H11 D-080/081 fija casinos/desbloqueos y premios de créditos/progreso sin órganos nuevos. Siguen pendientes fuentes/cantidades/probabilidades y obtención especial de nuevos COMMON/RARE/UNIQUE; UNIQUE no tiene recompra normal. No bloquea la expansión aprobada. | H6-T01–H6-T04; APP-032/033. |
| Q-H7-01 | RESUELTA para v1.0 por APP-035/D-084: conservar salas/apariencias/audio actuales y nuevo icono como excepción explícita; dirección H5/D-077 vigente. No implica FINAL por recurso ni QA móvil. | H7-T01–05 en H12. |
| Q-H8-01 | OPEN: dispositivos/versiones, rendimiento, distribución, hardware y cuentas disponibles. | H8-T01–H8-T06. |
| Q-H7-02 | OPEN, PARCIALMENTE RESUELTA: H11 D-080 define Casino02/03/04 con costes75/150/250 y cadena por casino previo. Permanecen provisionales el balance final y cualquier ubicación posterior no especificada. Pago único/permanencia D-059; sin contenido no se cobra. | H7-T09; H6-T02 bajo H11; APP-032. |
| Q-H8-02 | RESUELTA D-067: escala/fórmula/rachas y contratos de umbrales. Efectos/configuración concreta por crupier corresponden al contenido futuro. | H8-T09/10. |
| Q-H8-03 | OPEN: costes/apuestas/consecuencias WIN/LOSE/PUSH/rechazo/repetición por mano decisiva, y habilidades/fases específicas. Oferta voluntaria aprobada. | H8-T10/11. |
| Q-H9-01 | OPEN, PARCIALMENTE RESUELTA D-069: reglas generales de las siete familias aceptadas; Forced Wager y Last Organ sustituidos por contrato del jugador. Contenido Casino01 aceptado APP-031/D-078; costes/recompensas de futuros casinos siguen abiertos. No bloquear fixtures explícitos de pruebas. | H9-T03–07. |
| Q-H9-02 | RESUELTA para H9, D-069/071 y APP-025:60/5/2, pausa manual/segundo plano con REANUDAR, cierre tras primer reparto derrota sin extracción; devuelve indeterminada y conserva resultado confirmado. Apuesta de muerte súbita definitiva se decide como contenido H10, no bloquea fixture legal. | H9-T02. |
| Q-H10-01 | RESUELTA: D-074 y APP-028/029/030, cuatro familias/identidades configuradas, crítico equipado, bonus inicial75 y dirección PS2. Balance provisional medido, aceptación de entrega separada APP-031. | H10-T01–05. |

**Historial:** D-009 pasó de PROPOSED a SUPERSEDED por la elección explícita del ojo en D-026. D-007/013 conservan su texto histórico y remiten a D-025; el empate ya no garantiza conservar el órgano. APP-003 aprueba los casos restantes del ojo, no el cierre de H2.

## Implementación H5 — D-044–049

Mundo 3D + HUD 2D; cámara sentada móvil controlada (concreta la antigua cámara fija), órganos físicos ligados al inventario e interfaces rediseñadas. Guía [ART_DIRECTION.md](ART_DIRECTION.md), fases iniciales [H5_PLAN](docs/H5_PLAN.md), refinamiento D-050 abajo. Referencia recibida 2026-10-22; sus cifras/órganos no cambian reglas H4. Implementación verificada V-025–030; calidad artística y cierre aceptados en APP-016/D-053 tras las correcciones D-051/D-052; APP-015 CHANGES_REQUESTED se conserva como historial. H6 autorizado después por D-054 y cerrado D-063; H7 reanudado D-064 y cerrado APP-021/D-065.

## Refinamiento visual H5 autorizado D-050

Imagen retro más limpia, monitores médicos/implantes decorativos animados y displays físicos que muestran exclusivamente los totales públicos. Maniquí sintético con cinco espacios y drag-and-drop/selección+ranura, alternativa contextual y básicos gratuitos. Modelo/equipo/créditos/guardado existentes siguen siendo autoridad única. Secuencias visuales distintas de apuesta y habilidad; X-RAY muestra la próxima carta real consultada sin consumirla ni modificar probabilidades. Pérdida/cooldown/PUSH se representan después de liquidar una vez. Implementación y pruebas nuevas en H5-T19–24; no aprobadas por inferencia de V-027.

### Ejecución del refinamiento visual D-050

H5-T19–24 DONE por APP-016/D-053, verificadas V-028–030; APP-015 CHANGES_REQUESTED por D-051; evidencia anterior conservada. Totales públicos en dispositivos 3D, equipamiento real sobre maniquí con drag o selección/contexto, secuencias de apuesta y habilidad separadas. La animación comienza después del guardado; omitir/cancelar no cambia pagos, RNG, compromiso, propiedad ni cooldown. Reanudar no repite acciones económicas. El ojo consulta la misma carta real sin consumo. Ni monitores ambientales ni X-RAY introducen reglas. Detalles/recorridos en [H5_REFINEMENT](docs/H5_REFINEMENT.md).

## Corrección visual autorizada D-051

ACCEPTED: maniquí anatómico 2D real, ilustración propia retro industrial y cinco zonas del equipo actual; sustituye su representación 3D. Arrastrar instala tras validar; alternativa accesible selecciona órgano y ranura, después confirma con INSTALAR EN la ranura elegida. Correcciones locales del rostro y legibilidad de CRT; sin cambios de reglas/persistencia. H5-T25–29 DONE por APP-016/D-053, verificadas V-031–035: máscara frontal ajustada, cara con volumen propio, brazos/manos unidos, CRT legibles y maniquí 2D integrado. APP-015 CHANGES_REQUESTED histórico; APP-016 APPROVED y H5 COMPLETED; H6 se autoriza después mediante D-054.

D-052 ACCEPTED, IMPLEMENTED/VERIFIED V-032/033, prioriza T27 y añade T29: rostro con rasgos geométricos propios y continuidad de brazos/manos/dedos. La entrega corregida fue aceptada expresamente por APP-016/D-053; el rechazo anterior permanece como historial. Sin cambios de mecánicas.

## H6 autorizado — D-054

H5 cerrado APP-016/D-053; encargo posterior autoriza H6 completo, no H7. Reglas D-018–021 conservadas. Balance y tasa pueden ser PROVISIONAL centralizados; cifras definitivas siguen OPEN. APP-017 precisión/contrato, APP-018 migración de la mesa sin run y APP-019 oferta ×2 aceptadas expresamente, D-055–057; detalle en docs/H6_PLAN.md. APP-007 ya conserva reanudación al cerrar. Implementación/verificación V-037–040; guía H6_REVIEW y arquitectura H6_PLAN. Entrega y cierre aceptados APP-020/D-063. La posterior autorización D-064 habilita H7; no reabre reglas H6.

## H7: reglas definitivas de mapa, inventario y navegación

**CONFIRMED / ACCEPTED D-059/064; IMPLEMENTED y VERIFIED V-048.** Mapa3D low-poly como F5 fuera de run activa; Taller/Casino01 gratis. Taller compra/equipa mediante perfil único sin iniciar run. Seleccionar edificio/icono muestra información y enfoca cámara; ENTRAR AL TALLER/INICIAR RUN confirma. El casino inicia una sola run con equipo preparado e introducción H6; no reparte hasta REPARTIR. Final derrota/extracción/victoria → resultado → VOLVER AL MAPA, sin autorreinicio. Run activa se reanuda APP-007/D-056; legados conservan confirmación antes de abandonar fichas. Aceptación de entrega y cierre H7 registrados expresamente en APP-021/D-065; no se deducen de aprobar reglas.

Órganos comprados persistentes, no consumidos al iniciar/terminar run; pérdida efectiva aprobada es la causa de eliminación. No duplicar piezas ni restaurar pérdidas al volver al mapa. Ubicaciones se desbloquean con pago único en créditos permanentes, estado persistente y descuento atómicos, jamás fichas temporales ni segundo cobro. Costes configurables, precios/contenidos definitivos pendientes; ningún destino sin contenido se vende. Pruebas aisladas pueden usar valores PROVISIONAL.

Las tres frases antiguas del master que llamaban propuestas a estas reglas quedan SUPERSEDED por su bloque de decisiones definitivas. No volver a preguntarlas. Solo la presentación de inicio/resumen de D-056 se adapta; economía, guardado y órganos H6 permanecen.

## Historial H8–H12: reglas aprobadas frente a prototipos

D-060 ACCEPTED: blackjack tradicional, objetivos explícitos alternativos, presión universal separada de HP/fichas/progreso, fases/habilidades anunciadas y manos decisivas opcionales. La fórmula general fue concretada después por D-067; efectos/habilidades específicos y nuevos órganos no están elegidos. La implementación H8 posterior se detalla debajo. Economía y órgano reales siguen autoritativos; presión no crea créditos, ninguna manipulación oculta de mazo.

Bancarrota conserva H6; Apuesta forzada, Precio de la libertad, Cuenta atrás por manos, Desmantelamiento y Último órgano PROPOSED. El Collar tiene reglas principales ACCEPTED D-061 y será el primer alternativo completo en H9 tras bancarrota: 60 s reales incluyendo animaciones (D-067), 5 s por decisión con auto-plantarse, autorreparto 2 s sin órgano automático, comparación de saldos y muerte súbita, cancelación atómica de mano indeterminada al cero y derrota por abandonar/cerrar. Estas excepciones futuras NO cambian el flujo/reanudación H6/H7. Contrato completo y matriz COLLAR-01–13 en [ENCOUNTERS_PLAN](docs/ENCOUNTERS_PLAN.md).

Fórmula de presión ACCEPTED D-067. Efectos concretos, costes/ofertas, recompensas, módulos/vitales, apuesta especial de muerte súbita y selección de cuatro crupieres definitivos OPEN. 4–8 manos normales/8–12 jefe es hipótesis PROPOSED, no un resultado forzado. H10 define Casino 01; H11 expande; H12 pule/publica. H7 ya aceptado APP-021; H8 aceptado y cerrado APP-023/D-068; iniciar H9 requiere autorización posterior. Ninguna aprobación de diseño sustituye la aceptación de entrega.

## H8 autorizado — D-066

Encargo posterior al cierre H7 autoriza implementar Encounter Engine A–F, sin cerrar ni comenzar H9. D-060 se mantiene: BANKRUPTCY es primer objetivo compatible; presión no HP, fases/habilidades/ofertas separadas y manos decisivas opcionales. El desarrollo puede usar valores PROVISIONAL y recursos DEV aislados sin consecuencias permanentes. Fórmula de presión, umbrales/efectos, habilidades/costes/consecuencias definitivos y modos H9 siguen OPEN/PROPOSED. Plan y estado real en H8_PLAN/PROJECT_STATUS; esta aprobación no acredita ejecución.

### Evidencia histórica del prototipo H8

V-051–056: EncounterController/BANKRUPTCY, presión, fases, habilidad y oferta DEV implementados/verificados; guía H8_REVIEW. RunSession conserva cuatro crupieres, fichas/órganos/extracción/mapa. La animación consume resultados ya confirmados. Guardado v5 con migración conservadora y copias; lobby/mesa heredada compatibles. H8 READY_FOR_REVIEW,APP-022 pendiente; H9 sin iniciar.

**Estado histórico V-056, sustituido en fórmula/límites por D-067:** fuentes/fórmula, límites/umbrales/reacciones de presión, habilidades/costes/duraciones, apuestas/recompensas/consecuencias/repetición de ofertas y modos experimentales H9. Los valores DEV0–100/30–70, diagnóstico10/2/1 y oferta3/1/1 son ejemplos PROVISIONAL autorizados para probar infraestructura, sin convertirlos en reglas normales. D-060/061 conserva exactamente sus decisiones aceptadas; los temporizadores/modos no se implementan aquí.

## Ampliación definitiva H8 — D-067

La especificación P1–P6/F1–F4/H1–H4/M1–M5/E1–E3/G1–G2 sustituye las restricciones del prototipo anterior. Presión universal inicial0/límites0–100; victoria10/natural20; racha2+5/3y superiores+10; derrota−10 y racha0; PUSH0 mantiene racha. Sin aportes de importe/órganos/créditos. Umbrales específicos con descubrimiento al presentar, rearme/cola/prioridad/revalidación y cancelación sin consumir. No efectos universales al100.

Fases/habilidades/ofertas configurables finitas, sin máximo mecánico; condiciones AND/OR actuales y puntuales. Máximo una transición entre manos por resolución, prioridad mayor/orden, retornos explícitos sin restauración de recursos. PUSH decisivo devuelve apuesta y deja objetivo pendiente por defecto. Órganos/economía existentes conservados; insolvencia según objetivo/acciones válidas. Barra/valor/delta/reacciones/marcas y movimiento reducido obligatorios. Orden completo y contratos en docs/H8_PLAN.md. La entrega anterior V-056 fue sustituida y APP-022 quedó CHANGES_REQUESTED. La ampliación está ahora COMPLETED, APP-023 APPROVED/D-068.

Q-H8-02 queda RESUELTA respecto a fórmula/escala/rachas/reglas generales; configuraciones y efectos concretos por crupier siguen sin decidir. Q-H8-03 mantiene OPEN costes/contenido específico, con contratos generales ya aprobados. El Collar60segundos reales incluye animaciones según aclaración posterior; H9 no implementado.

### Entrega aceptada de D-067 (H8)

La ampliación implementa los contratos generales de presión/cola, fases con retornos, habilidades/ofertas múltiples, pipeline determinista y presentación. SaveCodec7 migra1–6 sin repetir pagos. Producción conserva los rivales BANKRUPTCY y balance H6; demo2 aislada configura los módulos adicionales. Ver [H8_PLAN](docs/H8_PLAN.md), [matriz](docs/testing/H8_TEST_PLAN.md) y V-057 en adelante. V-063 acredita11419 comprobaciones headless y405 renderizadas, sin fallos finales; V-064 audita la entrega. H8 COMPLETED, APP-023 APPROVED/D-068; APP-022 sigue CHANGES_REQUESTED histórico.

La presión universal aplica P1–P6 por mano liquidada, nunca por órgano o crédito. Las ofertas decisivas mantienen blackjack: coste/depósito anunciado, resultado único, PUSH devuelto con objetivo sin resolver por defecto. Una consecuencia explícita usa el resultado del encuentro; las reservas ajenas no reclamadas no se regalan al jugador al continuar. Solo un objetivo BANKRUPTCY real; las políticas alternativas se prueban con contratos sintéticos, sin iniciar H9.

## H9 vigente — D-069

Encargo posterior autoriza siete familias completas. Contratos generales ACCEPTED; siete estrategias implementadas, verificación final según PROJECT_STATUS; [especificación y auditoría](docs/milestones/H9_ENCOUNTER_FAMILIES.md). Forced Wager exige escalones del jugador; Last Organ protege su órgano crítico. Los conceptos anteriores B–F quedan históricos/sustituidos en lo que contradigan el nuevo encargo. Monedas de mesa siguen fichas de run, créditos persistentes solo cuando la acción los declare; no unificar carteras. Cobertura APP-024 y ciclo Collar APP-025 aprobados D-070/071, sin cambio silencioso de D-055/061. H8 cerrado; H10 no autorizado.


APP-026/D-072 CONFIRMED: Last Organ admite la misma unidad crítica en cooldown exclusivamente en su decisiva; la habilidad sigue bloqueada. Conservación/cancelación/PUSH mantienen el cooldown previo, sin sorteo de PUSH decisivo. Las apuestas ordinarias no reciben esta excepción.


Implementación H9: Factory cerrado de siete familias, configuración/contexto validados, SaveCodec8 y progresos/recibos únicos. [Reglas por familia](docs/milestones/H9_ENCOUNTER_FAMILIES.md#especificaciones-y-entrega), [arquitectura](docs/architecture/encounter-families.md). Los únicos reemplazos de reglas previas son los explícitos D-069/070/071/072. Las animaciones no pagan ni deciden resultados; cancelación de Collar no simula PUSH y sus pausas no autorizan abandono gratuito. UI y datos de prueba no fijan los cuatro crupieres H10.

Preguntas vigentes actualizadas2026-11-06: 26IDs, 11OPEN y15RESUELTAS. Q-H7-01 resuelta para v1.0 por APP-035; Q-H8-01 sigue pendiente. Las reglas APP-024/025/026 y aceptación APP-035 no se vuelven a consultar.

## Contenido H10 implementado — D-074–077

Casino01 usa cuatro familias en orden: Bankruptcy, Forced Wager, Dismantlement, Last Organ. [Diseño y fichas](docs/game-design/casino-01.md), [balance provisional](docs/balance/casino-01-balance.md). Fichas de run/créditos permanentes conservan H6; bonus75 solo primer jefe, marca persistente sin desbloqueos futuros. Crítico es ojo especial equipado real al continuar al jefe; sin él se explica y permite extracción. Dirección PS2 y entrega artística aceptadas APP-030 y APP-031/D-078 respectivamente. La configuración H6 previa y los apartados de sus hitos describen historial, no contenido nuevo de F5.

## Expansión H11 — D-079/080/081

Reglas confirmadas y recursos en [World Expansion](docs/game-design/world-expansion.md), [Casino02](docs/game-design/casino-02.md), [Casino03](docs/game-design/casino-03.md), [Casino04](docs/game-design/casino-04.md). Sin órganos nuevos; accesos75/150/250, primeras victorias100/150/200. Balance provisional medido; criterios y evidencia separados del cierre.

## Presentación y aprendizaje H12

IMPLEMENTED/VERIFIED en escritorio: guía contextual opcional14temas, progreso local separado del gameplay, mezcla ambiente/efectos, silencio, movimiento reducido y límite30/60; pausa/back/foco conservando D-071; áreas seguras y licencias offline. No cambia economía, probabilidades, presión, cooldown o reglas de órgano. [UX](docs/ui/H12_UX_POLISH.md), [accesibilidad](docs/accessibility/ACCESSIBILITY_CHECKLIST.md).

APP-035 APPROVED/D-084: recursos actuales/icono aceptados como excepción audiovisual v1.0, sin reclasificación FINAL automática. Q-H8-01 sigue OPEN para equipos/mínimos tras medición. Balance H12 medido sin modificar parámetros; duraciones largas a mínima requieren evaluación humana antes de ajustes. GateA Windows; B/C pendientes, sin aceptación de release ni publicación.
