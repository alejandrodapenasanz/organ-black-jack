# Audio de Casino 01

Implementados seis WAV PCM mono22050Hz originales: [carpeta](../../assets/audio/casino_01). Síntesis procedural de tonos/ruido amortiguado, sin samples externos ni voces. Son recursos reales importados por Godot; mezcla de eventos **provisional**, no audio final aprobado.

| Recurso | Uso |
| --- | --- |
| pressure.wav | Presión y órgano |
| phase.wav | Intro, fase, habilidad y decisiva |
| offer.wav | Reparto ambiental, oferta y empate |
| win.wav | Victoria de mano y natural |
| loss.wav | Derrota de mano/jugador |
| extraction.wav | Rival derrotado, extracción y final |

[audio_events.json](../../resources/casino_01/audio_events.json) vincula16 eventos. TablePresentation usa una voz de eventos a−14dB para limitar solapamientos y conserva ambiente/card/chip/relay/servo H5. Silenciar detiene también esta voz; ninguna reproducción decide un resultado. Headless omite reproducción y valida existencia/tipo/duración. Render comprueba integración y mute.

No se ha realizado escucha crítica de mezcla, masterización ni evaluación en altavoces móviles. La integración y su mezcla provisional se aceptaron dentro de H10 mediante APP-031/D-078. Esto no acredita pulido auditivo final ni escucha crítica. No se prometen sonidos de recursos inexistentes. [Procedencia general](../../assets/README.md).
