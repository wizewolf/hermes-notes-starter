# Registro de lo hecho

> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

Bitácora cronológica. Qué se hizo, cuándo y por qué.

---

## Contexto inicial

El usuario quería que Hermes descargara las transcripciones de Google Meet de una carpeta de Drive y generara en Obsidian una nota principal con resumen más notas derivadas (tareas, decisiones, próximos pasos), con participantes en todas.

Objetivo de fondo: poder preguntar "¿qué hizo el equipo del lunes a hoy?" y "¿qué idea tuve para este proyecto?". A futuro, un segundo cerebro que absorba reuniones, ideas y prompts — y más adelante audio.

Punto de partida: el perfil `notes` era un **clon literal** de otro perfil (mismas reglas, `MEMORY.md`, `USER.md` y un `state.db` con mensajes heredados).

---

## 2026-11-05 — Preparación del perfil

| Qué                                | Detalle                                                                                                                 |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Backup del heredado                | `~/.hermes/profiles/notes/backups/heredado-personal-YYYYMMDD/` con `config rules.md`, `SOUL.md`, `MEMORY.md`, `USER.md` |
| `SOUL.md` reescrito                | Identidad de archivista de notas + 7 reglas duras. "No sos un agente de código"                                         |
| `MEMORY.md` y `USER.md` reescritos | Hechos y preferencias reales del perfil, no los heredados                                                               |
| `config rules.md`                  | Reescrito y rotulado como documentación. **Hermes no lo carga**                                                         |
| `.env`                             | Copia del global + `OBSIDIAN_VAULT_PATH`. Permisos `600`                                                                |
| Provider                           | tu proveedor elegido configurado. Otros descartados                                                                     |
| Modelo                             | `tu_modelo_preferido`; fallback `modelo_de_respaldo`                                                                    |
| Vault                              | Estructura creada + `AGENTS.md` con el contrato                                                                         |
| Plantillas                         | 10 iniciales en `_sistema/plantillas/`                                                                                  |
| Skill `meet-notes`                 | Creada y registrada, con `scan_drive.py` y `ledger.py`                                                                  |
| Pruebas                            | Smoke tests de identidad, ruta del vault y frontmatter. Modelo verificado en ~1,3 s                                     |

### Modelos que se probaron y no sirvieron (ejemplos)

- `modelo_xyz` → 404 "Function not found for account".
- `modelo_abc` → cuelga a los 90 s.

---

## 2026-11-06 — Autenticación, descubrimiento y piloto

### OAuth de Google Drive

URL generada, autorizada por el usuario, código canjeado. `LIVE_CHECK_OK`. Token en `google_token.json` con permisos `600`.

**Decisión de diseño:** el redirect `http://localhost:1` falla después de aprobar porque no hay servidor escuchando. Es esperado: se copia la URL completa de la barra y se pasa a `--auth-code`.

### El descubrimiento que cambió el diseño

Se asumía "una subcarpeta por reunión con su transcripción". La realidad de la carpeta de Drive:

| Tipo                          | Cantidad               |
| ----------------------------- | ---------------------- |
| Google Docs `Notes by Gemini` | 26                     |
| Google Docs `Transcript`      | 3 (una vacía, de 15 s) |
| Videos `.mp4`                 | 15                     |
| Chat `.txt`                   | 2                      |
| Shortcut                      | 1                      |

**No hay una carpeta por reunión**: es una carpeta plana más dos carpetas por fecha.

Y el hallazgo que cambió todo: **cada doc de Gemini incluye la transcripción verbatim completa al final**, bajo `<Sesión> - Transcripción`. Solo 3 docs `Transcript 2` existen separados, pero casi todas las reuniones tienen verbatim adentro de la nota.

Verificado con dos casos:

| Reunión          | Doc `Transcript 2` | Transcripción embebida      |
| ---------------- | ------------------ | --------------------------- |
| 2026-09-22 11:00 | no existe          | **101 KB** (1h47)           |
| 2026-09-28 12:23 | no existe          | **18 KB**                   |
| 2026-09-25 16:06 | 15 KB              | 5 segundos (la nota mentía) |

### Decisiones del usuario

| Pregunta                     | Decisión                           |
| ---------------------------- | ---------------------------------- |
| ¿Qué fuentes?                | Transcript + Gemini notes          |
| ¿Duplicados English/Spanish? | Quedarse con español               |
| ¿Títulos faltantes?          | Nombre neutro `Reunion sin titulo` |
| ¿Alcance inicial?            | Piloto de 4 reuniones              |

### Piloto

4 reuniones procesadas → 22 notas:

| Reunión                                               | Proyecto   | Notas                                              |
| ----------------------------------------------------- | ---------- | -------------------------------------------------- |
| 2026-09-22 11:00 — Sincronización de datos climáticos | Proyecto B | principal + Temas + Decisiones + Tareas            |
| 2026-09-25 13:34 — sin título                         | Proyecto A | principal + Temas + Decisiones + Tareas            |
| 2026-09-25 16:06 — sin título                         | Proyecto A | principal + Temas + Decisiones + Tareas + Blockers |
| 2026-09-28 12:23 — sin título                         | Proyecto A | principal + Temas + Decisiones + Tareas            |

Más 4 notas de personas, 1 de proyecto y 4 transcripciones en `90 - Transcripts/`.

Verificación: 0 links rotos, frontmatter válido, ledger con 7 entradas.

### Taxonomía del cerebro

Pregunta del usuario: ¿las notas van en `Obsidian Vault/notas` o en vaults separados?

**Respuesta: un solo vault, sin contenedor.** Vaults separados rompen wikilinks, backlinks, grafo, búsqueda y triplican backup/sync. La única separación válida es por audiencia (trabajo vs personal), que ya existe en los profiles.

Se crearon 4 carpetas nuevas y 4 plantillas:

| Carpeta              | Plantilla        |
| -------------------- | ---------------- |
| `50 - Prompts/`      | `prompt.md`      |
| `60 - Ideas/`        | `idea.md`        |
| `70 - Decisiones/`   | `decision.md`    |
| `80 - Aprendizajes/` | `aprendizaje.md` |

**Principio central: el proyecto es un dato, no una carpeta.** Una idea puede servir a dos proyectos; en carpetas no tiene dónde ir.

### Reorganización del material heredado

13 archivos sueltos en la raíz → 4 notas.

| Qué era                         | Archivos | Destino                                                                |
| ------------------------------- | -------- | ---------------------------------------------------------------------- |
| Derivadas del 22/09             | 5        | Contenido único mergeado en `- Temas.md`. Borradas                     |
| CodeGraph por proyecto + Repaso | 6        | Tabla consolidada en `40 - Proyectos/Workstream Generico.md`. Borradas |
| `archivo_contexto_nuevo.md`     | 1        | Recreado como `50 - Prompts/contexto-inicial-generico.md`              |
| `TODO.md`                       | 1        | `00 - Inbox/2026-11-06 - Pendientes Hermes.md`                         |

**Se borraron también** `Proyecto_A.md` y `Proyecto_A 1.md`, ambos de 0 bytes, porque hacían ambigua la resolución de `[[Proyecto A]]`.

**Hallazgo que justificó el borrado:** la nota heredada `Proximos pasos y decisiones.md` decía `[Grupo] Evaluar flujo de trabajo en proyectos del equipo` cuando la fuente de Gemini dice `[Homero Simpson]`. Un resumen intermedio con la atribución cambiada. De ahí la regla: **ir a la fuente, no a la nota que resume la nota**.

### Proyecto nuevo: Workstream Generico

Las charlas con integrantes de otro equipo sobre lo que cada uno va encontrando no son de `Proyecto A` ni de `Proyecto B`: son un workstream propio. Se creó `40 - Proyectos/Workstream Proyecto X.md` con:

- Estado por proyecto (5 repos, rutas, qué tiene cada uno, métricas de indexación).
- Sincronización pendiente por repo.
- Path y contenido del seed SDD.
- Reglas de trabajo (no conectar sin permiso, no commits sin confirmación, preguntar primero, `mtto` no se toca).
- Referencias (estándar v4, memoria en la nube, herramientas de grafo).

### Roles de las personas

Discusión: ¿`rol` es cargo o descripción?

**Regla final:** `rol` es el **cargo**. Fuente preferida directa. Si se deduce de las reuniones, **se permite**, con dos condiciones: la evidencia se cita en el cuerpo, y la nota queda `estado: revisar` hasta confirmar. Un cargo inferido sin evidencia citada no se escribe.

| Persona        | `rol`             | `equipo`        | `estado`  | Origen                      |
| -------------- | ----------------- | --------------- | --------- | --------------------------- |
| Homero Simpson | lider de proyecto | equipo_generico | procesada | Confirmado por Bart         |
| Bart Simpson   | desarrollador     | equipo_generico | procesada | Dicho por él                |
| Lisa Simpson   | desarrollador     | equipo_generico | revisar   | Cargado por Bart            |
| Marge Simpson  | lider tecnico     | equipo_cliente  | revisar   | Deducido + evidencia citada |

**Continuidad:** cuando Homero sale de vacaciones, Bart queda a cargo como líder. Va en `## Continuidad` del cuerpo, no en el frontmatter.

Evidencia de Marge como líder técnico (citada en su nota):

> _"yo estoy como intermediario haciendo la orquestación de qué está por trabajar, qué es lo siguiente"_

Más: otorga accesos al equipo de GitHub de los repos, evalúa el flujo de tickets en "los proyectos de su equipo" y explora memoria compartida a nivel equipo.

---

## Decisiones tomadas

| Decisión                                | Razón                                                               |
| --------------------------------------- | ------------------------------------------------------------------- |
| Un solo vault, sin `notas/`             | El valor está en el grafo; el contenedor no aporta nada funcional   |
| Proyecto como dato, no carpeta          | Una idea puede servir a varios proyectos                            |
| `descartada` no se borra                | Evita volver a proponer lo mismo en seis meses                      |
| Ideas no pasan por el inbox             | Si ya sabés que es una idea, es una idea                            |
| Tickets no entran al vault              | El sistema de tickets es la única verdad; espejar crea dos verdades |
| Binarios no entran al vault             | Inflan repo, sync e índice                                          |
| Nombres neutros en vez de inventar tema | Un tema inventado es peor que "Reunion sin titulo"                  |
| Español sobre inglés en duplicados      | Es el idioma de trabajo                                             |
| Solo Google Docs                        | Los PDFs viejos no son transcripciones y no hay extractor           |
| Cron **no**                             | Manual hasta estar convencido; después automático                   |

## Descartado

| Cosa                      | Por qué                                              |
| ------------------------- | ---------------------------------------------------- |
| Provider OpenRouter       | Se usa solo tu proveedor elegido                     |
| PDFs como fuente          | Exportados de Gemini Notes, sin extractor disponible |
| Videos `.mp4`             | Sin transcripción de audio en el pipeline            |
| Chat `.txt` de la reunión | Bajo valor, v1                                       |
| Carpeta `Referencias/`    | Se creará cuando duela                               |
| Carpeta `Archivo/`        | `estado: descartada` ya archiva                      |
| `dominios` en personas    | Propuesto, no aprobado todavía                       |

---

## Estado al cierre (2026-11-06)

```
Vault:   25 notas + AGENTS.md · 0 links rotos · 0 duplicados
Ledger:  7 entradas
Drive:   26 notas de Gemini → 21 reuniones distintas → 4 procesadas, 17 pendientes
Cron:    no configurado
```
