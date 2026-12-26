# Casino 04 — THE BLACK CHAPEL

Configuración: `resources/casino_04/casino_04.tres`. H11, BALANCE PROVISIONAL. Entrada: Completar CASINO 03 y250 créditos. Capital180 fichas, apuesta10–60, paso2. Primer jefe+200 créditos; repetición sin ese bonus. Hito narrativo: `black_chapel_cleared`.

| Orden | Rival / ID | Familia | Reserva |
| ---: | --- | --- | ---: |
| 1 | EL SACRISTÁN / `sexton` | hand_countdown | 120 |
| 2 | LA CONFESORA / `confessor` | last_organ | 180 |
| 3 | EL RELICARIO / `reliquary` | dismantlement | 260 |
| 4 | EL PONTÍFICE / `pontiff` | collar | 350 |

Las reservas son fichas físicas; el motor conserva medios de ficha exactos. Collar reemplaza su reserva nominal por el saldo del jugador al entrar. [Reglas de progresión](world-expansion.md).

## EL SACRISTÁN

Cuenta manos como plegarias.

Fases: Liturgia → Sacrificio.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "id": "hand_countdown",
  "initial_hands": 8,
  "name": "ALCANZA LA META ANTES DE AGOTAR LAS MANOS",
  "target_units": 480
}
```

Habilidad `deadline`: ÚLTIMO AVISO: PUSH también consume mano; el objetivo y el mazo no cambian.

## LA CONFESORA

Exige testimonio en carne propia.

Fases: Liturgia → Sacrificio.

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

## EL RELICARIO

Su cuerpo sostiene tres reliquias mecánicas.

Fases: Liturgia → Sacrificio.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "components": [
    {
      "consequences": [
        {
          "amount": 1,
          "kind": 6,
          "message": "CABLE DE OFRENDA EXTRAÍDO · Sin objeto de inventario.",
          "target": "component_0"
        }
      ],
      "dependencies": [],
      "id": "component_0",
      "mandatory": true,
      "name": "CABLE DE OFRENDA",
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
          "message": "RELICARIO EXTRAÍDO · Sin objeto de inventario.",
          "target": "component_1"
        }
      ],
      "dependencies": [
        "component_0"
      ],
      "id": "component_1",
      "mandatory": true,
      "name": "RELICARIO",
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
    },
    {
      "consequences": [
        {
          "amount": 1,
          "kind": 6,
          "message": "NÚCLEO VOTIVO EXTRAÍDO · Sin objeto de inventario.",
          "target": "component_2"
        }
      ],
      "dependencies": [
        "component_1"
      ],
      "id": "component_2",
      "mandatory": true,
      "name": "NÚCLEO VOTIVO",
      "offer": "extract_2",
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

Oferta `extract_2`: WIN extrae componente; LOSS permite reintentar; PUSH conserva oportunidad. Órgano opcional con reglas normales. Sin órganos de recompensa. Apuesta interna40.

## EL PONTÍFICE

Su campana iguala todas las fortunas al comenzar.

Fases: Liturgia → Sacrificio.

Configuración de familia (unidades internas: dos por ficha):
```json
{
  "automatic_bet_policy": "previous_or_minimum",
  "between_hands_ms": 2000,
  "decision_limit_ms": 5000,
  "duration_ms": 60000,
  "id": "collar",
  "initial_balance_policy": "match_player_run_balance",
  "name": "EL COLLAR",
  "sudden_wager_units": 40
}
```

Habilidad `bell`: El reloj sigue: gana quien tenga más fichas al finalizar. Empate: muerte súbita. La reserva inicial iguala tus fichas.

Presión: avisos30/60/90; transiciones y efectos visibles en HUD/avisos. Una habilidad u oferta solo ejecuta comandos existentes del Encounter Engine. Audio y diálogo provienen de catálogos comunes de expansión; apariencia identificada por el ID del rival. No unidades orgánicas de recompensa. [Mediciones](../balance/world-progression.md).
