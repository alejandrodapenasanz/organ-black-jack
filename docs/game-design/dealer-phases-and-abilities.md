# Fases y habilidades del crupier

Reglas aceptadas: D-067, F1–F4/H1–H4. H8-T16 implementa los componentes y sus adaptadores; T17 integra su ejecución automática en el orden completo entre manos, y T18 añade avisos/guardado final. No es un catálogo de crupieres H10.

Una definición contiene una lista finita de fases, con la primera como inicial, transiciones identificadas y habilidades identificadas. No hay límite mecánico de ocho fases ni una habilidad. Las condiciones usan estado público y hechos de la resolución; AND/OR/NOT permiten combinarlas sin acceder a cartas ocultas.

Las transiciones salientes compiten por prioridad numérica descendente y orden de declaración. Se descartan candidatos inválidos y se prueba el siguiente. Solo una puede confirmarse por ID de mano. El destino no provoca una segunda transición inmediata. Los retornos requieren una transición explícita; bajar presión por sí solo no revierte una fase. Se recomienda histéresis en los umbrales, pero no es una regla universal de gameplay.

Cada habilidad declara ID, presentación, fases permitidas, condiciones de activación y validez, prioridad, grupo de incompatibilidad opcional, coste de presión explícito, duración, cooldown, repetición, permanencia y efectos de entrada/salida. Las activaciones automáticas y las solicitudes explícitas usan el mismo conjunto de estados. Prioridad y orden resuelven conflictos; un intento rechazado no consume coste. Los cambios y costes se validan como lote antes de confirmar los contadores.

La duración se descuenta una vez por mano confirmada; al caducar comienza el cooldown. Salir de una fase desactiva sus habilidades exclusivas. Una habilidad permanente continúa durante el encuentro salvo desactivación explícita; finalizar limpia todo el estado de encuentro. Ninguno de estos cambios restaura órganos ni vuelve a liquidar una mano.

`EncounterAbilitySet` posee las unidades de estado. El acceso singular `encounter_ability` permanece como alias de compatibilidad a la primera unidad, sin duplicarla. El guardado conserva estados por ID y rechaza identificadores duplicados, fases inexistentes o conflictos activos incompatibles. `EncounterEffectState` valida lotes de acciones declarativas; solo almacena reglas del encuentro, solicitudes y avisos, nunca otro inventario o saldo.

Evidencia de componentes: V-060 en [VALIDATION](../VALIDATION.md). Integración posterior V-061/062: arbitraje automático, ofertas y consecuencias, avisos visibles y reanudación. La evidencia final se registra por suite y entorno; una importación por sí sola no acredita estos flujos.
