# V3 — Organ Blackjack de terror con vida y órganos

Encargo del propietario, 2026-12-26 (D-092). Implementado y verificado técnicamente; **pendiente de aceptación del propietario** (READY_FOR_REVIEW). Escena principal: `horror_game.tscn`. El modo clásico (mapa, casinos, duelo V2) se conserva en el código y en `world_hub.tscn`, pero ya no es la escena de arranque.

## Reglas (arcade, D-095)

**Una mano en cuatro pasos.** 1) Eliges un órgano de tu barra y lo apuestas: **su poder actúa durante esa mano**. El rival apuesta uno de los suyos (se anuncia con su poder). 2) Se reparten 2 cartas a cada uno; la segunda es **secreta** para el otro (D-093). 3) Pides o te plantas; si te pasas pierdes al momento; después juega el rival y se revelan las manos. 4) Resultado:

- **Ganas:** tu órgano vuelve a tu cuerpo (puedes volver a apostarlo) y **el del rival es para tu inventario**; el rival pierde 25 de vida por órgano. Blackjack natural cura además 10.
- **Pierdes:** te arrancan el órgano apostado (pérdida permanente) y **−25 de vida por órgano**.
- **Empate:** tu órgano vuelve; nadie sangra.

Se mantiene la **vida** (100, visible en el corazón) para que el estado se lea de un vistazo. Usar un poder ya **no cuesta vida**: el coste es arriesgar ese órgano.

| Órgano | Poder | Nivel 1 (orgánico) | Nivel 2 (cibernético, bestial) | Nivel 3 (abisal; ojo de cabra) |
| --- | --- | --- | --- | --- |
| Ojo | MIRADA | ves la próxima carta del mazo | las 2 próximas | las 3 próximas |
| Cerebro | LECTURA | ves su carta secreta desde el reparto | y anulas su poder | y anulas su poder |
| Mano | TRUCO | cambias 1 carta tuya (tócala) | hasta 2 | hasta 3 |
| Pulmón | SEGUNDO ALIENTO | si te pasas, escupes esa carta (1 vez) | 2 veces | 3 veces |
| Corazón | TODO O NADA | ganas 2 órganos; si pierdes, pierdes 2 | ganas 2; si pierdes, solo el corazón | ganas 3; si pierdes, solo el corazón |

El rival usa los mismos poderes con su órgano apostado: cerebro = conoce tu total exacto, ojo = no pide una carta que le pasaría, mano = cambia su carta más baja entre 12 y 16, pulmón = se salva de pasarse, corazón = se lleva dos.

- **IA del rival:** pide con menos de 12, se planta con 19+, y entre medias pide si va por debajo de tu total estimado (visible + 7) y el riesgo de pasarse es aceptable (riesgo por arena 0,35/0,40/0,50/0,45; +0,15 con tensión alta).
- **Fin de partida:** **VICTORIA** si el rival llega a 0 de vida o se queda sin órganos (te llevas también los que le queden, la recompensa de la arena y la marcas conquistada). **DERROTA** si llegas a 0 de vida, te quedas sin órganos o te rindes entre manos. **En ambos casos conservas todo lo ganado** (va al inventario/nevera).
- **Experiencia:** +10 por mano ganada, +5 por natural, +50 × nº de arena por victoria, +10 por derrota. Subir del nivel N al N+1 cuesta 100 × N; cada nivel nuevo paga 25 × nivel créditos.
- **Pantalla final:** VICTORIA (dorado) o DERROTA (rojo) entra con golpe, destello, temblor y rayos giratorios; cada órgano ganado salta uno a uno en su marco de familia con explosión de partículas y sonido de tono creciente (más grande cuanto mejor la familia); los créditos suben contando; la barra de experiencia se llena y estalla «¡NIVEL N!» al subir. Tocar acelera; al final, TIENDA o CONTINUAR. Durante la partida, cada órgano ganado vuela al contador BOTÍN y tu órgano rebota al volver.
- **Tensión:** solo interna, nunca se muestra. Sube al ganar (+15, natural +20), baja al perder (−10); desde 70 el rival arriesga más. Alimenta luces, viñeta y latido.

## Arenas (menú principal, D-094)

El menú es un carrusel de edificios al estilo de las arenas de Clash Royale: la sala 3D de cada edificio a pantalla completa, nombre y rivales, flechas o deslizar para cambiar, botón JUGAR o DESBLOQUEAR, y los 5 órganos que esa arena desbloquea en la tienda. Las arenas se compran **en orden con créditos** (que se obtienen vendiendo órganos y ganando partidas). Cada partida enfrenta a uno de los 4 rivales del edificio al azar.

| Arena | Edificio | Precio | Rivales | Órganos del rival | Victoria |
| --- | --- | ---: | --- | --- | ---: |
| 1 | El Quirófano | gratis | Celador, Recaudador, Carnicero, Cirujano | 5 orgánicos | 40 |
| 2 | La Fábrica de Deudas | 150 | Fichador, Notaria, Capataz, Auditor | 2 orgánicos + 3 cibernéticos | 80 |
| 3 | El Mercado Rojo | 400 | Frigorista, Tasadora, Intermediario, Conservadora | 1 org. + 2 ciber. + 2 bestiales | 140 |
| 4 | La Capilla Negra | 900 | Sacristán, Confesora, Relicario, Pontífice | 1 ciber. + 2 bestiales + 2 abisales | 250 |

Riesgo de la IA por arena: 0,35 · 0,40 · 0,50 · 0,45.

## Tienda (mercado negro)

- **Nevera (inventario):** cada órgano ganado se puede **IMPLANTAR** (se cose en su hueco y el que llevabas vuelve a la nevera) o **VENDER**.
- **Comprar** cualquier órgano de las arenas desbloqueadas; se cose en su hueco y el anterior va a la nevera. Los de arenas bloqueadas se ven en gris.
- Catálogo (nivel del poder: orgánico 1, cibernético 2, bestial 2, abisal 3; precio de compra/venta base 45/30, 160/90, 260/140, 420/220, por corazón ×1,3, cerebro ×1,2, mano ×0,9):

| Arena | Cerebro | Ojo | Pulmón | Corazón | Mano |
| --- | --- | --- | --- | --- | --- |
| 1 Orgánicos | Cerebro orgánico | Ojo orgánico | Pulmón orgánico | Corazón orgánico | Mano orgánica |
| 2 Cibernéticos | Coprocesador | Lente telescópica | Fuelle neumático (−5 daño) | Bomba de émbolo (+10 vida) | Pinza hidráulica |
| 3 Bestiales | Cerebro de pulpo (+4 al ganar) | Ojo de cabra (poder nivel 3) | Pulmón de ballena (−10 daño) | Corazón de toro (+25 vida) | Zarpa de mono (+6 al ganar) |
| 4 Abisales | Cerebro abisal (+5 al ganar) | Ojo sin párpado (−5 daño) | Pulmón de fosa (−10 daño) | Corazón negro (+30 vida) | Mano de relicario (+8 al ganar) |

Pasivas (también para el rival): **vida máx.** al empezar la partida; **−daño** al perder una mano (mínimo 5); **+vida al ganar** una mano, sin superar el máximo.

## Interfaz

Fuente: **Home Video Regular** de GGBotNet (CC0), copiada de ALABARDA_CYBERPUNK_H1 a `assets/fonts/home_video/`. La variante «Bold» no se usa: cada glifo va dentro de un rectángulo relleno (estilo OSD invertido); los títulos usan un engrosado sintético. En esta fuente las mayúsculas acentuadas (Ó, É…) se dibujan más bajas para que quepa la tilde.


La sala 3D ocupa toda la pantalla y la interfaz flota encima (rival, su vida y su BOTÍN arriba con sus órganos —el apostado resaltado—, sus cartas sobre la mesa, estado, tus cartas, acciones); el turno del rival se reproduce paso a paso (pide, cambia, escupe, se planta) sin desvelar el resultado antes de tiempo. Barra inferior estilo cartas: a la izquierda un corazón con la vida dentro, y las cinco cartas de órgano con el nombre de su poder y su nivel en puntos. Tocar una carta antes de repartir la elige como apuesta y muestra su poder; durante la mano la barra queda bloqueada. Con el ojo, las próximas cartas aparecen arriba a la derecha; con la mano, tus cartas brillan y se tocan para cambiarlas. Botones: RENDIRSE / APOSTAR y PEDIR / PLANTARSE. El menú muestra nivel y experiencia. Estilo terror: sala oscurecida con niebla roja, luces que parpadean, filtro de viñeta/grano/escaneo, destello rojo y temblor al recibir daño.

## Archivos

`scripts/horror/` (lógica: `horror_organ`, `horror_catalog`, `horror_arenas`, `horror_rules`, `horror_profile` (guardado v3 con nivel/experiencia, migra v1 y v2), `horror_match`, `horror_fonts`; UI en `ui/`), `horror_game.tscn`, `assets/shaders/horror_overlay.gdshader`. Perfil `user://organ_horror_profile.json`, separado del perfil clásico.

## Verificación (V-101, 2026-12-26, Godot 4.7.2 Windows)

- 2026-12-29, tras las reglas arcade (D-095): `run_horror_tests` 78/0 (poderes por nivel de ambos lados, victoria/derrota/rendición con botín, pasivas, experiencia, inventario, guardado v3 y migración), `check_horror_ui` 46/0 estable en 4 ejecuciones seguidas (apuesta, ojo, cerebro, vuelo al BOTÍN, VICTORIA/DERROTA con botín y experiencia, implantar, tienda, cambio de carta tocándola, rendición), `run_tests` 5409/0, `run_pressure_tests` 21/0, `check_pressure_presentation` 27/0, `check_encounter_review` 52/0. Capturas renderizadas revisadas: apuesta, turno con ojo, vuelo del botín, pantalla final (golpe, aparición de órganos, créditos y experiencia), menú y tienda.

- 2026-12-28, tras arenas/tienda/fuente: `run_horror_tests` 82/0, `check_horror_ui` 31/0, `run_tests` 5409/0, `check_pressure_presentation` 27/0, `check_encounter_review` 52/0; capturas de las 4 arenas, tienda y mesa revisadas.
- `--headless --script res://tests/run_horror_tests.gd`: 63 comprobaciones, 0 fallos (incluye IA del rival, turno registrado, quiebra del rival y uso de sus órganos).
- `--headless --script res://tests/check_horror_ui.gd`: 24 comprobaciones, 0 fallos (menú → partida → victoria → tienda → derrota).
- Regresión: `run_tests` 5409/0, `run_pressure_tests` 21/0, `check_pressure_presentation` 27/0, `check_encounter_review` 52/0 (estas dos actualizadas: la presión ya no se muestra).
- Capturas renderizadas D3D12 revisadas a 540×960. Sin prueba en móvil físico.
