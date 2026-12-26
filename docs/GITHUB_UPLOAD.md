# INF-T01 — Subida del proyecto a GitHub

Fecha: 2026-12-26. Estado: **DONE**, subida pública verificada. Encargo autorizado: «Sube este juego a mi perfil de github»; D-091/APP-041.

## Destino preparado

- Cuenta autenticada mediante GitHub CLI: `alejandrodapenasanz`.
- Repositorio: [alejandrodapenasanz/organ-black-jack](https://github.com/alejandrodapenasanz/organ-black-jack); creado para esta tarea tras comprobar que no existía.
- Visibilidad: **público**, elegida mediante APP-041 el 2026-12-26.
- Conservar la rama `master` y el historial local existente, cuyo commit inicial es `ab6689274ce94fdee742afd769fba91e12f262f4`.
- Incluir el estado actual del proyecto: código Godot, escenas, recursos, assets, metadatos `.uid`/`.import`, pruebas, herramientas y documentación, incluido el trabajo V2 aún en curso.
- Excluir lo ya ignorado por `.gitignore`: `.godot/`, exportaciones/builds temporales, perfiles de desarrollo, registros, credenciales y claves de firma. No se crean releases, automatizaciones ni paquetes móviles.

## Revisión antes de la subida

`git diff --stat` y `git ls-files --cached --others --exclude-standard` muestran el alcance. La revisión local `.godot/github_review.py` calcula inventario, tamaños y hashes; busca rutas sensibles y patrones de credenciales en archivos e historial sin imprimir valores. Manifiestos y registros permanecen ignorados. Esta comprobación reduce riesgos conocidos; no es una garantía absoluta de ausencia de secretos.

La subida guarda una instantánea de desarrollo, no acredita el cierre de V2/H12 ni sustituye pruebas de dispositivos. Se preserva la evidencia histórica V-097–099. V-100 verifica importación desde copia sin caché y tres suites headless: 5409 comprobaciones clásicas, 4402 de ronda competitiva y 14319 de duelo, total24130/0fallos; salidas0 y sin ERROR/WARNING. Godot4.7.2 en Windows. Inventario inicial723archivos,204UID,12755031bytes; se añade este documento para un total de724archivos. Revisión de rutas/patrones de credenciales y tamaño sin incidencias. No hay revisión visual o móvil nueva.

## APP-041 — Nombre y visibilidad del repositorio

- **Estado:** APPROVED, 2026-12-26. Respuesta literal: «Público — aprobar APP-041».
- **Tarea:** INF-T01.
- **Qué elegir:** crear `alejandrodapenasanz/organ-black-jack` privado (propuesto) o público. Privado permite guardar y trabajar antes de hacerlo visible a todo el mundo.
- **Documento revisable:** este archivo y el inventario de Git indicado arriba.
- **Pasos:** comprobar la cuenta y el nombre; revisar el alcance de archivos; elegir privado o público. Después se comprobarán `git remote -v`, `git rev-parse HEAD`, `git ls-remote origin refs/heads/master` y `gh repo view --json nameWithOwner,visibility,url`.
- **Resultado esperado:** el repositorio elegido contiene el mismo commit que la rama local, con visibilidad explícita y sin archivos ignorados.
- **Cómo responder:** «Privado», «Público», «Apruebo APP-041: privado/público» o indicar otro nombre/destino.
- **Origen:** ROADMAP, criterio INF-T01 «acordar cuenta, repositorio y visibilidad». No se vuelve a solicitar autorización para subirlo.

## Resultado

Repositorio público creado: [alejandrodapenasanz/organ-black-jack](https://github.com/alejandrodapenasanz/organ-black-jack). `origin=https://github.com/alejandrodapenasanz/organ-black-jack.git`; `master` sigue `origin/master` y es la rama predeterminada.

Instantánea de código: `48c4b2cb5019589c5b78638f3f4c90d5db3d4793`, con el commit inicial `ab6689274ce94fdee742afd769fba91e12f262f4` como ancestro. `git push --set-upstream origin master` terminó con salida0. `git rev-parse HEAD` y `git ls-remote origin refs/heads/master` coincidieron. API GitHub `repos/alejandrodapenasanz/organ-black-jack/git/trees/<commit>?recursive=1` contrastada con `git ls-tree -r HEAD`:724archivos/204UID y todos los objetos coinciden, respuesta sin truncar. Visibilidad PUBLIC verificada; estado local limpio tras publicar. Registro local `.godot/github-published.json`.

No se ha cambiado ningún archivo previo de código, escena, recurso o asset durante INF-T01; comparación SHA256 con el inventario inicial. Los documentos de seguimiento sí se actualizan para reflejar autorización, pruebas y tarea DONE; se publican en un commit posterior a la instantánea de código. Esta actualización documental no cambia la cobertura de pruebas. No queda trabajo funcional pendiente de INF-T01; V2/H12 mantienen sus pendientes propios.
