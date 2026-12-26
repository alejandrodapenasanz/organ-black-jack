# Requisitos y compra de accesos

WorldRequirement es un árbol de recursos con ALL/ANY, LOCATION_UNLOCKED, CASINO_COMPLETED, COMPLETED_COUNT y NARRATIVE_FLAG. Evalúa hechos persistentes del perfil; consultar no los modifica. Límites:16 niveles,32 hijos por grupo,256 como máximo en conteos; grupo vacío, hijos incompatibles y autorreferencias son inválidos. ALL exige todos; ANY al menos uno.

WorldCatalog valida referencias y dependencias. Rechaza ciclos declarados incluso si una rama OR podría romperlos: política conservadora de autoría. Simula alcanzabilidad sin dinero ni recompensas sobre un perfil temporal, detectando umbrales/conjunciones que no pueden arrancar. Esta simulación no representa progreso del jugador.

WorldUnlocks.purchase valida destino/requisito/fondos/propiedad, descuenta y añade el ID una vez. GameController guarda ambos juntos con SaveStore y bloquea acciones si falla la escritura; reintentar persiste el mismo estado, no compra otra vez. Tras un cierre anterior al guardado confirmado, se restaura el último snapshot íntegro. No se pierde el archivo anterior por fallos de escritura.

Una ubicación ya adquirida no vuelve a exigir condiciones ni pago. Los requisitos de inicio de encuentro (ojo real, fondos/apuesta legal) continúan siendo responsabilidad de RunSession. No se confunden desbloqueo permanente, descubrimiento orgánico, propiedad de unidad y equipamiento.
