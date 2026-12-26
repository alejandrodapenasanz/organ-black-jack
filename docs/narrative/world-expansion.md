# Narrativa y sonido de la expansión

La fábrica registra deuda como turnos; el mercado trata la procedencia corporal como mercancía; la capilla convierte las apuestas en ceremonias mecánicas. Las doce fichas de casino documentan personalidad y condiciones reales. Cada configuración tiene un hito narrativo persistente de primera finalización, sin otorgar órganos ni servicios extra.

`resources/world_expansion/dialogues.json`:12 identidades,16 eventos por identidad, ES/EN. CAT preparado con fallback a ES cuando falta la categoría; no se afirma traducción CAT completa. CasinoPerformance consume eventos ya confirmados; no decide resultados ni modifica pagos. Introducción, mano, resultado, presión, fase, habilidad, oferta, órgano, derrota y extracción se resuelven desde el mismo catálogo.

`assets/audio/world_expansion/`: tres loops originales sintetizados (fábrica55Hz pulsante, mercado73,33Hz/tono440, capilla44/132Hz), mono22050Hz/16bit/3s. No muestras externas. `audio_events.json` reutiliza los cues originales de Casino01. Ambiente cambia por casino; silencio/movimiento reducido respetan controles existentes. Audio funcional y verificado como recurso/ejecución; mezcla provisional, sin escucha crítica ni validación física de altavoces móviles.
