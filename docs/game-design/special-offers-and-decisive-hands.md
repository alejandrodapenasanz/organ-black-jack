# Ofertas especiales y manos decisivas

Contrato aceptado D-067, M1–M5/E1–E3. H8 implementa infraestructura configurable, sin nuevas ofertas comerciales de producción ni reglas de las familias H9. El ×2 de H6 conserva aceptación, robo obligatorio, RNG y liquidación originales.

`EncounterOfferDefinition` declara ID, fase, condiciones de desbloqueo y validez, prioridad, caducidad en manos, repetición, decisión opcional/obligatoria, presentación, coste/recompensa y consecuencias explícitas de aceptar/rechazar/WIN/LOSE/PUSH. `EncounterOfferSet` elige por prioridad descendente y orden de declaración; solo una oferta está activa. Rechazos permiten examinar la siguiente candidata. Una oferta no se presenta repetidamente en una misma resolución.

Por defecto no es repetible, rechazar no consume nada y solo se acepta una vez por encuentro. La validez se vuelve a comprobar al decidir y antes de repartir. Invalidación previa cancela sin débito; cancelar después de aceptar pero antes de repartir devuelve el depósito. Una aceptación ya realizada cuenta para su política de repetición. Tras repartir no se permite cancelar la apuesta.

Las monedas admitidas son créditos reales del `PlayerProfile`, ningún recurso adicional, o marcadores exclusivos de la demo DEV anterior. Estos marcadores nunca aparecen en un perfil normal y no convierten a créditos/fichas/órganos. No existe otro inventario o cartera de producción. Los créditos de la oferta se reservan una vez; WIN/natural devuelve depósito y bonus, LOSE consume depósito, PUSH lo devuelve. Las consecuencias se anuncian antes de aceptar. Los campos de prueba no fijan precios ni recompensas definitivos.

Una mano decisiva reutiliza BlackjackEngine/RunEconomy. Opcionalmente fija una apuesta válida de fichas al aceptar; UI y controlador bloquean su modificación. No se reparten cartas automáticamente. El resultado financiero se liquida una vez y después se aplican las consecuencias configuradas. Por defecto PUSH deja `objective_resolved=false` y permite continuar; la política de repetición determina si podrá ofrecerse otra oportunidad. No queda una decisión pendiente sin salida.

También se admiten decisiones inmediatas (`decisive=false`): coste y recompensa se aplican al aceptar sin exigir una mano. Sirven como contrato de una acción legítima cuando un objetivo futuro permite continuar sin fichas. BANKRUPTCY conserva las reglas aprobadas. La interfaz del objetivo decide su política de insolvencia; si no existe apuesta financiada ni acción legítima, el motor no inventa fondos.

Una consecuencia explícita puede cerrar el encuentro o modificar un indicador público de objetivo. RunSession consume ese resultado normalizado. Al continuar tras un resultado que no agotó al rival, su reserva no se concede al jugador: `retired_reserves` conserva la contabilidad de esas fichas no reclamadas. La extracción sigue calculándose sobre las fichas reales del jugador. Los modificadores ordinarios ×1/×2 usan el liquidador existente y no alteran naturales; ×2 de riesgo establece el mismo multiplicador, sin multiplicaciones acumuladas.

Orden integrado: liquidación y órgano → presión/racha → final definitivo → cola de presión → decisiones → consecuencias y final → una transición → presentación → siguiente apuesta. Los hechos puntuales sobreviven a una decisión pendiente y se borran al terminar su resolución. Guardar/cargar no repite costes ni premios.

Evidencia de modelos y flujo: V-061 en [VALIDATION](../VALIDATION.md). T18 añade avisos visuales, esquema v7, regresión y guía de revisión. El cierre requiere aceptación expresa; la prueba técnica no la sustituye.
