# Casino 02 — THE DEBT FACTORY

Configuración: `resources/casino_02/casino_02.tres`. H11, BALANCE PROVISIONAL. Entrada: Completar CASINO 01 y75 créditos. Capital120 fichas, apuesta10–40, paso2. Primer jefe+100 créditos; repetición sin ese bonus. Hito narrativo: `debt_factory_cleared`.

| Orden | Rival / ID | Familia | Reserva |
| ---: | --- | --- | ---: |
| 1 | EL FICHADOR / `timekeeper` | forced_wager | 80 |
| 2 | LA NOTARIA / `notary` | price_of_freedom | 120 |
| 3 | EL CAPATAZ / `foreman` | bankruptcy | 180 |
| 4 | EL AUDITOR / `auditor` | hand_countdown | 240 |

Las reservas son fichas físicas; el motor conserva medios de ficha exactos. Collar reemplaza su reserva nominal por el saldo del jugador al entrar. [Reglas de progresión](world-expansion.md).

## EL FICHADOR

Mide la vida en turnos y cuotas.

Fases: Registro → Ejecución.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "id": "forced_wager",
  "name": "APUESTAS OBLIGATORIAS",
  "steps": [
    {
      "allow_raise": false,
      "fallback_units": 0,
      "id": "payment_0",
      "organ_id": "",
      "wager_units": 20
    },
    {
      "allow_raise": false,
      "fallback_units": 0,
      "id": "payment_1",
      "organ_id": "",
      "wager_units": 40
    },
    {
      "allow_raise": false,
      "fallback_units": 0,
      "id": "payment_2",
      "organ_id": "",
      "wager_units": 60
    }
  ],
  "target_units": 360
}
```

Habilidad `surcharge`: RECARGO: +2 fichas en próximos escalones; no cambia apuestas comprometidas.

## LA NOTARIA

Lee cada cláusula sin levantar la vista.

Fases: Registro → Ejecución.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "currency": 1,
  "id": "price_of_freedom",
  "name": "COMPRA TU LIBERTAD",
  "price": 160
}
```

Habilidad `renegotiate`: CLÁUSULA: tras tres manos, precio de salida -10 fichas. Pago explícito, sin créditos permanentes.

## EL CAPATAZ

Sólo respeta una caja vacía.

Fases: Registro → Ejecución.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "id": "bankruptcy",
  "name": "AGOTA LA RESERVA DEL CRUPIER"
}
```

Habilidad `audit`: Reserva expuesta. Debes vaciarla; no hay alteración de cartas ni pagos.

## EL AUDITOR

Cierra el balance al agotar las manos.

Fases: Registro → Ejecución.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "id": "hand_countdown",
  "initial_hands": 10,
  "name": "ALCANZA LA META ANTES DE AGOTAR LAS MANOS",
  "target_units": 600
}
```

Habilidad `deadline`: ÚLTIMO AVISO: PUSH también consume mano; el objetivo y el mazo no cambian.

Presión: avisos30/60/90; transiciones y efectos visibles en HUD/avisos. Una habilidad u oferta solo ejecuta comandos existentes del Encounter Engine. Audio y diálogo provienen de catálogos comunes de expansión; apariencia identificada por el ID del rival. No unidades orgánicas de recompensa. [Mediciones](../balance/world-progression.md).
