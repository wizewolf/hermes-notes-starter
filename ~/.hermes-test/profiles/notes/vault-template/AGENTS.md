# Contrato de notas — perfil notes (vault template)

Este archivo lo carga Hermes porque `terminal.cwd` apunta al vault. Define el frontmatter, tipos de nota, links permitidos y consultas.

## Estructura del vault

| Carpeta | Qué guarda |
|---|---|
| `00 - Inbox/` | Lo que todavía no se sabe qué es. Se vacía al clasificar |
| `10 - Reuniones/<proyecto>/` | Nota principal de cada reunión + derivadas |
| `20 - Daily/` | Daily del equipo + una derivada por integrante |
| `30 - Personas/` | Una nota por integrante. Es un hub |
| `40 - Proyectos/` | Una nota por proyecto. Es un hub |
| `50 - Prompts/` | Prompts reusables: propósito, límites, resultado observado |
| `60 - Ideas/` | Ideas con estado y proyecto. **Plano**, nunca por carpeta de proyecto |
| `70 - Decisiones/` | El "por qué" de decisiones que atraviesan proyectos |
| `80 - Aprendizajes/` | Síntoma → causa raíz → cómo detectarlo |
| `90 - Transcripts/<proyecto>/` | Texto crudo. Fuente, no se edita |
| `_sistema/` | Plantillas y ledger. No es contenido |

## El proyecto es un dato, no una carpeta

`proyecto` es un campo del frontmatter. La excepción es `10 - Reuniones/` y `90 - Transcripts/`, donde el volumen lo justifica.

```yaml
proyecto: "[[Nombre del Proyecto]]"   # meet, daily, derivada, persona, proyecto
proyecto: ["[[Proyecto A]]", "[[Proyecto B]]"]  # idea, prompt, decision, aprendizaje
proyecto: []   # todavía sin proyecto
```

## Frontmatter

```yaml
tipo: meet | daily | derivada | persona | proyecto | idea | prompt | decision | aprendizaje | inbox
participantes: []
estado: ...
tags: []
```

| Tipo | Obligatorio además |
|---|---|
| `meet`, `daily` | `fecha`, `hora`, `proyecto`, `fuente`, `drive_file_id`, `transcript` |
| `derivada` | `fecha`, `hora`, `principal`, `proyecto`, `categoria` |
| `persona` | `rol`, `equipo` |
| `proyecto` | `proyecto`, `estado_proyecto` |
| `idea` | `fecha`, `proyecto`, `estado`, `origen` |
| `prompt` | `creado`, `proyecto`, `para`, `estado` |
| `decision` | `fecha`, `proyecto`, `estado` |
| `aprendizaje` | `fecha`, `proyecto` |
| `inbox` | `fecha` |

## Ideas

| Estado | Qué significa |
|---|---|
| `semilla` | Una frase. No se desarrolló |
| `explorando` | Tiene alcance, costo y riesgos |
| `aprobada` | Genera ticket o proyecto nuevo |
| `descartada` | Se evaluó y no va. **No se borra** |

## Links

Permitidos:
- Derivada → principal.
- Principal → proyecto, cada participante, el transcript.
- Persona → sus reuniones y dailies.
- Proyecto → sus reuniones, ideas, decisiones, prompts.
- Idea → proyecto (o ninguno), y la reunión donde nació.

Prohibidos:
- Derivada ↔ derivada.
- Reunión ↔ reunión directo.
- Idea ↔ idea, aprendizaje ↔ aprendizaje, prompt ↔ prompt.

## Personas

| Campo | Semántica |
|---|---|
| `rol` | Cargo, no descripción de lo que hace en una reunión |
| `equipo` | A qué equipo pertenece |
| `## Continuidad` | Quién queda a cargo en su ausencia. Va en el cuerpo |

## Consultas

- Por rango: filtrar por `tipo` y `fecha` en el frontmatter.
- Por proyecto: filtrar por `proyecto` en el frontmatter (no por carpeta).
