# Información oculta v2

D-085 y APP-036/038. Autoridad conoce mazo/cursor/descarte, ambas manos, apuestas selladas, órganos y loadouts, intenciones, efectos y auditoría. Solo la autoridad modifica esos objetos.

Cada observación contiene saldo público, contador/turno, mano propia, primera carta de banca, mano rival oculta hasta resultado y acciones propias. Inventario de cartas/presupuesto/orgánicos propios, consulta legítima y señal genérica de defensa son privados. Nunca fusionar snapshot autoritativo con DTO visible. Al liquidar se muestran manos/resultados, no identidad de trampas ni historial privado.

Bot recibe exactamente observation(id), no referencia al modelo, semilla o Deck. Las defensas reaccionan a interferencia genérica. FALSE SIGNAL tiene superficie marcada no fiable; nunca falsifica contabilidad/cartas públicas/lista de acciones legales. Rechazo no devuelve nombres de stock rival. Datos devueltos son copias primitivas; mutarlos no cambia autoridad.

Pruebas: variar mano/stock oculto preservando información pública produce mismas decisiones del bot; búsqueda de campos prohibidos, mutación de observación, peek autorizado sin consumo, defensa sin identidad, registro privado tras resultado. Persistencia/debug guardan secretos localmente: esto no es protección antitrampas frente al propietario del proceso offline.
