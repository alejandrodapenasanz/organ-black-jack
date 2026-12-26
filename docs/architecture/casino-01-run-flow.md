# Flujo y persistencia de Casino 01

`WorldHub.casino_config` carga [casino_01.tres](../../resources/casino_01/casino_01.tres) antes de añadir GameController. Una mesa y un perfil permanecen vivos en mapa/casino/taller; no hay autoload ni economía paralela. La configuración H6 permanece para partidas antiguas y pruebas explícitas.

```mermaid
flowchart TD
  M[Mapa] --> I[Confirmar Casino 01 / INTRO]
  I --> E[Encuentro 1, 2 o 3]
  E -->|Victoria| D[DECISION]
  D -->|Extraer| X[EXTRACTED / recibo neto]
  D -->|Continuar / requisito válido| I
  D -->|Después del tercero y ojo válido| B[INTRO del jefe / crítico congelado]
  B --> J[Last Organ]
  J -->|Victoria| C[COMPLETED / extracción + primer bonus]
  E -->|Derrota| L[LOST / sin extracción]
  J -->|Derrota| L
  X --> R[Resumen / Volver al mapa]
  C --> R
  L --> R
  R --> M
```

Orden de una mano: motor confirma pago→órgano confirma resultado→EncounterController observa/decide terminal→checkpoint RESOLUTION→animación/recogida→RunSession.after_collection→checkpoint→nueva decisión. La victoria descarta cola y avisos de presión juntos, incluso si el proceso se cierra antes de recoger. Habilidades/ofertas/fases son datos H8/H9. El journal alimenta CasinoPerformance, que no puede pagar, robar ni resolver objetivos.

Esquema9 solo para contenido `casino01_h10`: guarda configuración congelada, `critical_slot`, ID crítico resuelto, premio configurado, recibo `first_clear_bonus` y `profile.casino_progress.casino_01={run,bonus,content}`. CasinoProgress concede una vez al ejecutar la primera victoria; decode únicamente valida/restaura. Perfil ya completado puede jugar de nuevo con bonus0. Los campos usan enteros normalizados al leer JSON y se rechazan formas/tokens incoherentes.

Compatibilidad1–8 conservada. Encuentros anteriores se escriben en8; lobby/legacy retienen versiones anteriores y pueden transportar progreso permanente. No se sustituye una run antigua por contenido H10 al cargarla. GameController preserva original antes de migrar; SaveStore usa temporal+rename y checksum. Error de escritura bloquea acciones hasta guardar el mismo estado, sin repetir premio. Error de lectura conserva original y presenta recuperación existente.

[Matriz de procesos, corrupción y reintento](../testing/H10_TEST_PLAN.md). No protección contra edición deliberada del usuario ni servicios externos.
