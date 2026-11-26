# Pipeline `meet-notes`
> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

Seis etapas, todas idempotentes. Si una no puede correr, se detiene y avisa: no se inventa el paso faltante.

---

## Etapa 0 — Verificar autenticación

```bash
setup.py --check        # ¿hay token?
setup.py --check-live   # ¿el token sirve de verdad?
```

Si responde `NOT_AUTHENTICATED`, hay que rehacer el OAuth (ver `05 - Errores`).

---

## Etapa 1 — Escanear

```bash
$PY $SK/scan_drive.py --folder-id ID_de_carpeta_de_Drive --only-docs
```

Recorrido recursivo. Devuelve JSON con `id`, `name`, `mimeType`, `path`, `modifiedTime`.

---

## Etapa 2 — Agrupar y filtrar

1. **Agrupar por reunión**: mismo código de Meet (`codigo_de_reunion_ejemplo`) o mismo `<fecha> <hora>` → una sola reunión. Un transcript y su nota de Gemini son **la misma reunión**.
2. **Deduplicar idioma**: si hay par `(English)` / `(Spanish)`, gana español. El inglés se registra como `idioma_descartado`.
3. **Filtrar contra el ledger**: `ledger.py check <file_id> <modifiedTime>`.

---

## Etapa 3 — Descargar

```bash
$PY $GW drive download <file_id> \
  --output "<vault>/90 - Transcripts/<proyecto>/YYYY-MM-DD_HHMM - <tema>.txt" \
  --export-mime text/plain
```

Solo Google Docs. Cualquier otro formato se saltea y se informa al final.

El archivo en `90 - Transcripts/` es la fuente: **no se edita**.

---

## Etapa 4 — Clasificar

### Tipo

| Señal | Tipo |
|---|---|
| Ronda de cada integrante, "daily" / "standup" / "parada" | `daily` |
| Agenda, temas, decisiones, clientes, tickets | `meet` |
| Ninguna clara | preguntar |

### Tema y nombre

- Con tema real (`Sincronizacion sobre datos climaticos`, `Proyecto: Jardín Cerrado`) → se usa tal cual, sin acentos ni `:`.
- `Meeting started <fecha>` o código de Meet pelado → **`Reunion sin titulo`**. No se inventa tema.
- Formato: `YYYY-MM-DD HHMM - <Meet|Daily> - <Tema>.md`

### Proyecto

Buscar en `40 - Proyectos/` y en los proyectos conocidos. Sin coincidencia o ambigua → **preguntar**.

### Participantes

| Fuente | Cómo |
|---|---|
| Transcript | lista de `Asistentes` |
| Notas de Gemini | línea `Invitado` (viene concatenada, a veces con email) |
| Sin atribución | `participantes: []` + `estado: revisar` + `participantes_sin_identificar: <n>` |

Resolver los nombres con: corchetes de `Próximos pasos`, roster de `30 - Personas/`, y —si la fuente atribuye intervenciones por nombre— los hablantes del transcript.

Ignorar `The group`, `El grupo`, `El equipo`: no son personas.

---

## Etapa 5 — Escribir

Plantillas en `_sistema/plantillas/`.

### Derivadas: solo si hay contenido

| Derivada | Se crea si… |
|---|---|
| `- Temas.md` | hubo al menos un tema tratado |
| `- Decisiones.md` | se tomó o se dejó explícita una decisión |
| `- Tareas.md` | alguien quedó con algo a hacer |
| `- Proximos pasos.md` | pasos sin responsable asignado |
| `- Blockers.md` | apareció un bloqueo |

Una derivada vacía no se crea.

### Mapeo desde notas de Gemini

| Sección de Gemini | Va a |
|---|---|
| `Resumen` | `## Resumen` de la principal |
| `Decisiones` | `- Decisiones.md` ("Requiere más debate" → `## Quedó sin decidir`) |
| `Próximos pasos` (`* [Nombre] …`) | `- Tareas.md`; los `[The group]` → `## Sin responsable asignado` |
| `Detalles` | `- Temas.md`, conservando timestamps |
| `Sin resumen / detalles no producidos` | principal con `estado: revisar` y `Resumen: sin_datos` |

---

## Etapa 6 — Registrar

```bash
$PY $SK/ledger.py mark <file_id> <modifiedTime> --name "<archivo>" --notas "<rutas>"
```

Recién después de escribir **todas** las notas de esa reunión. Si se corta a mitad, no se marca: la próxima corrida rehace.

---

## Fuentes reales de la carpeta

| Tipo | Reconocimiento | Se procesa |
|---|---|---|
| Transcripción verbatim | Doc `- Transcript 2` | ✅ |
| Notas de Gemini | Doc `- Notes by Gemini` / `- Notas de Gemini` | ✅ |
| Duplicado en inglés | `(English)` | ❌ gana español |
| Video | `video/mp4` | ❌ sin transcripción de audio |
| Chat | `text/plain` `- Chat` | ❌ v1 |
| Shortcut | `google-apps.shortcut` | ❌ |

### El hallazgo que cambió el diseño

**Cada doc de Gemini incluye la transcripción completa al final**, bajo el encabezado `<Sesión> - Transcripción`.

Solo existen 3 docs `- Transcript 2` separados, pero casi todas las reuniones tienen verbatim dentro de la nota. El pipeline lo corta y lo guarda en `90 - Transcripts/`.

Consecuencia práctica: **no hace falta el doc `Transcript 2`** para tener la transcripción.

Caso testigo: la nota de Gemini de una reunión decía "transcripción de 5 segundos" mientras el `Transcript 2` de esa misma reunión tenía 23 minutos. Por eso la regla es **comparar contenido, no confiar en la nota**.

---

## Límites conocidos

| Límite | Motivo |
|---|---|
| No procesa videos | No hay transcripción de audio en el pipeline (habría que sumar Whisper) |
| No procesa PDFs | Las "transcripciones" viejas en `otro_perfil/google-meet/transcripts/` son PDFs exportados de Gemini Notes. Se decidió no instalar poppler |
| No une reuniones de días distintos | Aunque sean el mismo tema |
| No renombra notas existentes | Solo crea |

---

## Modo piloto

Antes de un barrido grande: procesar 4 reuniones, mostrar rutas creadas, frontmatter y links. No seguir sin confirmación.

- Se usó para el arranque (4 reuniones → 22 notas).
- Para una reunión nueva suelta, es innecesario.