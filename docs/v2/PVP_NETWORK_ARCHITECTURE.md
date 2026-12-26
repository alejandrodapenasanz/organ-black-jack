# Preparación para PvP futuro

Solo contrato arquitectónico, **sin servidor, cuentas, matchmaking ni PvP funcional**. HumanInput/BotInput/RemoteInput convergen en solicitud `(participante,acción,datos,revisión)`. La autoridad valida estado/ventana/recursos y ejecuta secuencia determinista; cliente no declara saldo/cartas/pérdidas. Presentación solo observa.

Futura autoridad remota debe autenticar identidad fuera del payload, usar secuencias/IDs idempotentes, conservar sesión/recibos y RNG secreto, entregar solo observation(id), reanudar desde revisión confirmada y aplicar tiempos de servidor. Retransmitir misma acción nunca paga dos veces. Una revisión obsoleta se rechaza y permite resincronizar.

Reproducción local de comandos y estado hash sirve para guardar/probar. No es autenticación ni firma criptográfica contra un atacante. El seed/snapshot/log privado jamás viajaría al otro cliente. Pérdidas permanentes futuras requieren recibo de autoridad confiable, no declaración unilateral. Transporte, identidad, reconexión online, observabilidad servidor y prevención de fraude siguen PENDIENTES fuera de alcance.
