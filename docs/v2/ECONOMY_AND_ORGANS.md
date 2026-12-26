# Economía y órganos v2

2026-11-11. V2-T02/06/07. Dirección D-085 aceptada; APP-037 APPROVED, D-087. SaveCodec10 y perfil real conservados.

## Base existente

PlayerProfile.credits paga compras permanentes. RunEconomy usa medias fichas y extracción de beneficio de campaña. OrganInventory conserva identidad, OrganEquipment slots, OrganShop confirmación única y SaveStore temporal/rename. Solo un especial funcional: ojo. Cinco básicos gratuitos sin habilidad/no apostables; recompra no revive ID perdido.

WIN aplica cooldown hasta siguiente crupier; LOSS pierde; PUSH ordinario sortea50/50; decisiva Last Organ conserva. Compromiso previo o durante turno y consulta separada. D-029/030/034 y APP-026 siguen vigentes en campaña. El prompt deja PUSH según modo y no define fin de cooldown en Duelo.

## APP-037 — Propuesta orgánica del Duelo

**Recomendación:** un especial real equipado opcional por mano, antes de repartir o durante turno. WIN/natural conserva con cooldown hasta finalizar duelo; LOSS elimina esa unidad; PUSH conserva sin sorteo y restaura disponibilidad previa. Cancelación de ronda no resuelta restaura estado anterior. Básicos siguen gratuitos, sin habilidad/apuesta; jugar sin órgano siempre posible. Sin premios especiales inventados.

Ojo: una consulta real por mano; otro participante puede consumir la carta antes de tu próxima acción. Reiniciar proceso no libera cooldown ni revierte pérdida confirmada. Bot usa inventario temporal sometido a mismos límites, sin transferencias de órganos al humano. La preparación exacta de inventarios sigue pendiente; no dar ventajas externas ilimitadas.

**Alternativa:** PUSH50/50 también en Duelo. Recomendamos conservar para que una mano empatada no pierda permanentemente el órgano. Es excepción solo de Duelo; no reabre campaña.

**Revisar:** E equipado→WIN/cooldown→terminar duelo/liberar; LOSS→E ausente al reiniciar; PUSH→mismo E disponible; cancelar→restaurar sin sorteo; cerrar sin resultado→reanudar; básico→sin habilidad/apuesta. Fallo de escritura antes de commit no publica pérdida. Casos futuros, no ejecución acreditada.

**Responder:** «Apruebo APP-037: PUSH conserva en Duelo», «APP-037: mantener PUSH50/50» o ajustes. AGENTS exige consultar órganos/economía; §8 deja esta regla abierta.

## Persistencia prevista, no implementada

Construir candidato aislado con saldos/resultados/órganos/consumos y recibo `(duel_id,round_id)`. Validar, escribir snapshot, después publicar. Error bloquea nuevas acciones hasta recuperar misma transacción; nunca repetir sorteo ni retirar otro órgano. Cancelar no deshace recibo durable. Una pérdida ya guardada antes del crash sigue válida; un crash por sí mismo no provoca pérdida.

Versionar solo al integrar sesión. Preservar v1–10, IDs, créditos, progreso/desbloqueos y campaña activa; copia hash antes de migrar. No convertir fichas de run a capital competitivo. Recursos temporales y ajustes separados. Pruebas con perfiles aislados, nunca sobre el perfil personal.


Aprobaci?n expl?cita recibida2026-11-11; las alternativas anteriores se conservan como historial. No implica entrega ni pruebas ejecutadas.
