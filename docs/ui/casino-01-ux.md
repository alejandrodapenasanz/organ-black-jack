# UX de Casino 01

Entrada desde mapa con confirmación, capital existente y texto de primer premio/requisito de ojo. La mesa conserva ajustes/taller, saldo disponible, reserva del rival, familia/objetivo, progreso, presión y fase. Banda de diálogo breve no bloqueante. Los datos económicos usan fichas; créditos permanentes se muestran aparte.

Ofertas: términos antes de ACEPTAR/RECHAZAR; apuesta de órgano y uso de habilidad siempre explícitos. La decisiva del jefe anuncia pérdida/PUSH y exige seleccionar el ojo. Recaudador muestra siguiente importe y escalones; Carnicero muestra componentes y los retira físicamente al extraerlos.

Tras1–3 se muestran neto, extracción estimada y siguiente rival. Antes del jefe, ojo real y consecuencia; si falta, explicación y CONTINUAR deshabilitado. EXTRAER sigue disponible. Victoria final muestra conversión neta y bonus inicial separado, sin elegir un quinto rival. VOLVER AL MAPA conserva el resumen hasta confirmarlo.

Doble pulsación bloqueada por GameController/transiciones. Un fallo de escritura mantiene bloqueo y recuperación; reintentar guarda el estado actual, sin volver a conceder recompensa. Reabrir restaura contexto y componentes.

Ventanas verificadas:360×640,390×844,450×800,768×1024,1280×720. Aspecto portrait centrado en horizontal; controles y paneles dentro del viewport. Reducir movimiento y silencio aplican también a personajes/eventos H10. Las ventanas no equivalen a tacto/áreas seguras de iOS/Android físico. [Pruebas y capturas](../testing/H10_TEST_PLAN.md).
