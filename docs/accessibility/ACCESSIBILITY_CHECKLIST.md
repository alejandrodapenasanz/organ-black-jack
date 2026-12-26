# Accesibilidad H12

Estado2026-11-04. VERIFIED aquí significa código/pruebas de escritorio, no certificación de accesibilidad móvil.

| Requisito | Evidencia | Estado / límite |
| --- | --- | --- |
| Movimiento reducido | Preferencia existente aplicada a cámara y secuencias; persiste | VERIFIED escritorio |
| Silencio y mezcla independiente | Ambiente/efectos0–100;0 no reproduce; tabla oculta no filtra ambiente | VERIFIED preferencias/UI |
| Resultados sin depender del color | WIN/LOSS/PUSH, importes, consecuencias y estado escritos, además de color/icono | VERIFIED visual/modelo |
| Reglas consultables |14 temas, consejo contextual, progreso persistente | VERIFIED |
| Pausa | Explícita y por foco; retorno no reanuda solo; Collar conserva contrato | VERIFIED simulación; dispositivo pendiente |
| Texto | Guía34, ajustes30–36 unidades lógicas, fallback legible; scroll | VERIFIED capturas; ajustes de texto del SO no integrados |
| Contraste | Tema industrial con texto claro sobre panel oscuro; revisar texto deshabilitado, CRT y luz exterior | Revisión visual parcial; no ratio WCAG certificado |
| Tacto | Botones principales132; márgenes/insets comunes; confirmaciones comerciales conservadas | VERIFIED coordenadas; tacto/densidad real pendiente |
| Orientación | Portrait de producción; horizontal comprobada como caso de robustez | VERIFIED ventanas; rotación física pendiente |
| Tutorial sin repetición forzada | Marcar leído avanza; se puede releer; no intercepta decisiones | VERIFIED |
| Audio alternativo | Cues acompañan estados visibles; no requisito de audición para objetivos | VERIFIED código; escucha final pendiente |
| Flashes/vibración | No vibración ni flash nuevo; no efectos estroboscópicos añadidos | Inspección; no análisis temporal de fotosensibilidad |
| Velocidad de animación | No ajuste global nuevo; mantener tiempo real del Collar | No incluido; no prometerlo |
| TalkBack/VoiceOver y navegación asistida | Sin prueba de dispositivo/lector | NO VERIFICADO |

Cobertura y comandos: [plan de pruebas](../testing/H12_TEST_PLAN.md). No se desactivan pérdidas permanentes, decisiones ni temporizadores aprobados bajo una opción visual.
