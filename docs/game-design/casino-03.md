# Casino 03 — THE RED MARKET

Configuración: `resources/casino_03/casino_03.tres`. H11, BALANCE PROVISIONAL. Entrada: Completar CASINO 02 y150 créditos. Capital150 fichas, apuesta10–50, paso2. Primer jefe+150 créditos; repetición sin ese bonus. Hito narrativo: `red_market_cleared`.

| Orden | Rival / ID | Familia | Reserva |
| ---: | --- | --- | ---: |
| 1 | EL FRIGORISTA / `cold_keeper` | dismantlement | 120 |
| 2 | LA TASADORA / `appraiser` | last_organ | 180 |
| 3 | EL INTERMEDIARIO / `broker` | forced_wager | 240 |
| 4 | LA CONSERVADORA / `curator` | bankruptcy | 300 |

Las reservas son fichas físicas; el motor conserva medios de ficha exactos. Collar reemplaza su reserva nominal por el saldo del jugador al entrar. [Reglas de progresión](world-expansion.md).

## EL FRIGORISTA

Conserva cuerpos como mercancía.

Fases: Tasación → Liquidación.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "components": [
    {
      "consequences": [
        {
          "amount": 1,
          "kind": 6,
          "message": "BOMBA DE FRÍO EXTRAÍDO · Sin objeto de inventario.",
          "target": "component_0"
        }
      ],
      "dependencies": [],
      "id": "component_0",
      "mandatory": true,
      "name": "BOMBA DE FRÍO",
      "offer": "extract_0",
      "retry_loss": true,
      "reward": "",
      "type": "implant",
      "unlock": {
        "children": [],
        "comparison": "ge",
        "field": "hands",
        "mode": 3,
        "number": 1,
        "text": ""
      }
    },
    {
      "consequences": [
        {
          "amount": 1,
          "kind": 6,
          "message": "SELLADO TORÁCICO EXTRAÍDO · Sin objeto de inventario.",
          "target": "component_1"
        }
      ],
      "dependencies": [
        "component_0"
      ],
      "id": "component_1",
      "mandatory": true,
      "name": "SELLADO TORÁCICO",
      "offer": "extract_1",
      "retry_loss": true,
      "reward": "",
      "type": "implant",
      "unlock": {
        "children": [],
        "comparison": "ge",
        "field": "pressure",
        "mode": 0,
        "number": 0,
        "text": ""
      }
    }
  ],
  "id": "dismantlement",
  "name": "DESMANTELAMIENTO"
}
```

Habilidad `support_failure`: El primer componente desconectado eleva la presión10. Las extracciones restantes dependen de la anterior.

Oferta `extract_0`: WIN extrae componente; LOSS permite reintentar; PUSH conserva oportunidad. Órgano opcional con reglas normales. Sin órganos de recompensa. Apuesta interna40.

Oferta `extract_1`: WIN extrae componente; LOSS permite reintentar; PUSH conserva oportunidad. Órgano opcional con reglas normales. Sin órganos de recompensa. Apuesta interna40.

## LA TASADORA

Valora tu ojo por su procedencia.

Fases: Tasación → Liquidación.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "critical_id": "equipped_eye_at_entry",
  "decisive_offer": "critical_extraction",
  "id": "last_organ",
  "name": "ÚLTIMO ÓRGANO"
}
```

Habilidad `critical_audit`: Tu ojo es la garantía. Perderlo termina la run; no se entrega ni reemplaza ningún órgano.

Oferta `critical_extraction`: Apuesta20 y el ojo real equipado al entrar. WIN conserva y gana; LOSS pierde ojo y run; PUSH conserva sin sorteo. Cooldown permite arriesgar, sin habilidad. Apuesta interna40.

## EL INTERMEDIARIO

Cada cuota compra unos segundos de confianza.

Fases: Tasación → Liquidación.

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
      "wager_units": 40
    },
    {
      "allow_raise": false,
      "fallback_units": 0,
      "id": "payment_1",
      "organ_id": "",
      "wager_units": 60
    },
    {
      "allow_raise": false,
      "fallback_units": 0,
      "id": "payment_2",
      "organ_id": "",
      "wager_units": 80
    }
  ],
  "target_units": 600
}
```

Habilidad `surcharge`: RECARGO: +2 fichas en próximos escalones; no cambia apuestas comprometidas.

## LA CONSERVADORA

Nunca vende por debajo de su reserva.

Fases: Tasación → Liquidación.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "id": "bankruptcy",
  "name": "AGOTA LA RESERVA DEL CRUPIER"
}
```

Habilidad `audit`: Reserva expuesta. Debes vaciarla; no hay alteración de cartas ni pagos.

Presión: avisos30/60/90; transiciones y efectos visibles en HUD/avisos. Una habilidad u oferta solo ejecuta comandos existentes del Encounter Engine. Audio y diálogo provienen de catálogos comunes de expansión; apariencia identificada por el ID del rival. No unidades orgánicas de recompensa. [Mediciones](../balance/world-progression.md).
