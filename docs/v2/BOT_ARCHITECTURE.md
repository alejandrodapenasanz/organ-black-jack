# Bots v2

V2-T04,2026-11-11. Autoridad DuelSession → observation(id) → política pura → solicitud con revisión → autoridad. La política no recibe motor/mazo/seed/registro, inventario privado ajeno ni saldo de preparación rival. HUMAN/BOT/REMOTE son tipos de controlador; no reglas distintas por asiento. REMOTE es contrato futuro, sin red implementada.

EASY: umbral básico, apuesta mínima y uso sencillo de consumibles. NORMAL: decisiones por total propio/carta visible de banca y defensas contextuales. HARD: además riesgo según diferencia pública/rondas restantes, soft totals, ojo/PEEK legítimo. Todos validan acciones por la misma autoridad. Errores de EASY no cambian baraja ni pagos. Políticas reproducibles sin aleatoriedad privilegiada; configuración de dificultad fuera del RNG de mazo.

## APP-040 — Paridad de órgano y acceso

El catálogo actual solo tiene ojo especial. Para concretar la prohibición de ventajas externas ilimitadas proponemos que Duelo admita como máximo el ojo especial equipado del humano. Si lo tiene disponible, el bot recibe un ojo temporal equivalente; si no, ninguno recibe órgano apostable. No regalar al humano ningún especial ni transferir órgano del bot. Básicos permanecen fuera de apuesta. Ambos mantienen mismo presupuesto30 y catálogo de cartas. Elegir EASY/NORMAL/HARD no cambia inventario, saldo o probabilidades. La unidad humana perdida sigue siendo permanente; la del bot dura ese duelo.

Alternativa: bot siempre con ojo, pero introduce asimetría si humano lo perdió. Recomendación: paridad, para cumplir igualdad de oportunidades con el catálogo existente sin inventar recompensas.

Verificar: humano con ojo→ambos pueden comprometer uno; sin ojo→ambos juegan sin órgano; cambiar dificultad→mismas oportunidades; pérdida→no reaparece al reabrir; recuperar básico→sin habilidad; recompra→nuevo ID habilita igualdad siguiente duelo. Casos de diseño, todavía no prueba de integración.

Responder «Apruebo APP-040: paridad de ojo» o ajustes. V2-T04/06/07. Origen: AGENTS sobre órganos/balance y §§7/11 del prompt. No cambia órganos de campaña.


ACCEPTED,2026-11-11, D-090. Respuesta literal: ?Apruebo APP-040: paridad de ojo?. Implementaci?n y evidencia se registran por separado.
