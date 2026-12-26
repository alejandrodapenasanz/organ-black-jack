# Contenido de casino y persistencia H11

RunCasinoConfig conserva cuatro RunDealerDefinition y las reglas económicas existentes. Amplía casino/content IDs, completion_flag, environment_id y catálogos JSON de diálogo/audio. Dealer añade appearance_id/personality; identidad, escena, variante, reserva, reglas, objetivo, fases, habilidades, ofertas y selección crítica siguen en los recursos existentes. H11 usa IDs de definición propios, validados como identificadores, sin clases ejecutables desde snapshots.

SaveCodec10 incorpora `profile.world.flags` y progreso de varios casinos. Cada recibo `casino_progress[id]` guarda run/bonus/content. Se mantienen los esquemas1–9 y la decodificación aislada; los primeros datos H11 se emiten al guardar desde el nuevo hub o iniciar una run nueva. Guardado de lobby/mesa heredada v10 no exige un EncounterController inexistente; las runs sí mantienen su esquema estricto. No se inventan victorias al migrar.

CasinoProgress concede bonus/flag una vez por casino. RunSaveCodec restaura reglas congeladas de la run, comprobando casino/content/flag contra contenido local; apariencia/escena/catálogos se toman de recursos conocidos. El guardado no contiene rutas ejecutables. Flags guardadas deben corresponder exactamente a casinos completados; un flag sin recibo o un casino desconocido se rechaza. Casino01 conserva su recibo H10 y bonus75, sin añadirle una flag nueva retroactiva.

SaveStore conserva checksum, escritura temporal/rename y backup de versiones antiguas; los perfiles ilegibles se preservan y la recuperación es explícita. La pérdida o cancelación de manos y los recibos de monedas siguen en los modelos H3/H6/H9. Sin nuevo autoload, engine o wallet.
