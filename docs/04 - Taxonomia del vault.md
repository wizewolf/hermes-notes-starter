# Taxonomía del vault

> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

El contrato completo vive en `<vault>/AGENTS.md`, que es lo que el agente lee. Acá está explicado con el porqué.

---

## Un solo vault

**Decisión: un único vault, sin contenedor `notas/`.**

| Alternativa                                 | Por qué se descartó                                                                                                                               |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| Varios vaults (reuniones / prompts / ideas) | Rompe wikilinks entre vaults, backlinks, grafo, Dataview/Bases, búsqueda. Triplica backup y sync. Y "un cerebro partido en tres no es un cerebro" |
| Un vault con todo adentro de `notas/`       | Obsidian resuelve links por nombre, no por ruta: no aporta nada funcional. Suma un prefijo permanente en cada path que toquen scripts y cron      |

La única separación válida es por **audiencia** (trabajo vs personal), y eso ya existe un nivel más arriba, en los profiles de Hermes.

---

## Estructura

| Carpeta                        | Qué guarda                                                            |
| ------------------------------ | --------------------------------------------------------------------- |
| `00 - Inbox/`                  | Lo que todavía no se sabe qué es. Se vacía al clasificar              |
| `10 - Reuniones/<proyecto>/`   | Nota principal de cada reunión + derivadas                            |
| `20 - Daily/`                  | Daily del equipo + una derivada por integrante                        |
| `30 - Personas/`               | Una nota por integrante. Es un hub                                    |
| `40 - Proyectos/`              | Una nota por proyecto. Es un hub                                      |
| `50 - Prompts/`                | Prompts reusables: propósito, límites, resultado observado            |
| `60 - Ideas/`                  | Ideas con estado y proyecto. **Plano**, nunca por carpeta de proyecto |
| `70 - Decisiones/`             | El "por qué" de decisiones que atraviesan proyectos                   |
| `80 - Aprendizajes/`           | Síntoma → causa raíz → cómo detectarlo                                |
| `90 - Transcripts/<proyecto>/` | Texto crudo. Fuente, no se edita                                      |
| `_sistema/`                    | Plantillas y ledger. No es contenido                                  |

### Lo que quedó afuera a propósito

| Candidata      | Por qué no                                                                                                         |
| -------------- | ------------------------------------------------------------------------------------------------------------------ |
| `Referencias/` | Cuando duela. Hoy viven dentro de la nota que las usa                                                              |
| `Archivo/`     | No hace falta: `estado: descartada` archiva sin mover nada                                                         |
| `Tickets/`     | **El sistema de tickets es la única verdad.** El vault referencia el ID, no lo espeja. Dos verdades = una se pudre |
| `Diario/`      | Es otro hábito, no otra carpeta                                                                                    |

---

## El proyecto es un dato, no una carpeta

`proyecto` es un campo del frontmatter. La excepción es `10 - Reuniones/` y `90 - Transcripts/`, donde el volumen lo justifica y la pertenencia es única.

Motivo: una idea puede servir a `Proyecto A` y a `Proyecto B` al mismo tiempo. En carpetas no tiene dónde ir.

```yaml
proyecto: ["[[Proyecto A]]", "[[Proyecto B]]"]   # sirve a los dos
proyecto: []                                        # todavía sin proyecto
```

**Tipo del campo según la nota:**

| Tipo                                        | Formato                                      |
| ------------------------------------------- | -------------------------------------------- |
| `meet`, `daily`, `derivada`, `proyecto`     | string, un solo proyecto: `"[[Proyecto A]]"` |
| `idea`, `prompt`, `decision`, `aprendizaje` | lista: `["[[x]]", "[[y]]"]`                  |

Un filtro por proyecto debe contemplar los dos.

`proyecto: []` no es un error: es la bandeja de la que salen los proyectos nuevos.

---

## Frontmatter

```yaml
tipo: meet | daily | derivada | persona | proyecto | idea | prompt | decision | aprendizaje | inbox
participantes: []
estado: ...
tags: []
```

| Tipo          | Obligatorio además                                                   |
| ------------- | -------------------------------------------------------------------- |
| `meet`        | `fecha`, `hora`, `proyecto`, `fuente`, `drive_file_id`, `transcript` |
| `daily`       | ídem                                                                 |
| `derivada`    | `fecha`, `hora`, `principal`, `proyecto`, `categoria`                |
| `persona`     | `rol`, `equipo`                                                      |
| `proyecto`    | `proyecto`, `estado_proyecto`                                        |
| `idea`        | `fecha`, `proyecto`, `estado`, `origen`                              |
| `prompt`      | `creado`, `proyecto`, `para`, `estado`                               |
| `decision`    | `fecha`, `proyecto`, `estado`                                        |
| `aprendizaje` | `fecha`, `proyecto`                                                  |
| `inbox`       | `fecha`                                                              |

`estado` no significa lo mismo en todos:

| Tipo                        | Valores                                              |
| --------------------------- | ---------------------------------------------------- |
| `meet`, `daily`, `derivada` | `procesada` / `revisar`                              |
| `idea`                      | `semilla` / `explorando` / `aprobada` / `descartada` |
| `prompt`                    | `experimental` / `probado` / `descartado`            |
| `decision`                  | `vigente` / `reemplazada`                            |

**Valores sin acentos** (`lider de proyecto`, no `líder`) para que los filtros no fallen por una tilde. El cuerpo sí lleva acentos.

---

## Ideas

| Estado       | Qué significa                                           | Qué la mueve                              |
| ------------ | ------------------------------------------------------- | ----------------------------------------- |
| `semilla`    | Una frase. No se desarrolló                             | Aparece el problema concreto que resuelve |
| `explorando` | Tiene alcance, costo y riesgos                          | Se aprueba o se descarta                  |
| `aprobada`   | Genera ticket en el sistema de tickets o proyecto nuevo | —                                         |
| `descartada` | Se evaluó y no va. **No se borra**                      | —                                         |

Reglas:

1. Se captura directo en `60 - Ideas/`. **No pasa por el inbox**: si ya sabés que es una idea, es una idea. El inbox es para lo que no sabés qué es.
2. `descartada` lleva `motivo_descarte`. Se conserva para no volver a proponer lo mismo en seis meses.
3. `aprobada` se linkea desde el proyecto en `## Ideas`, y el trabajo real vive en el sistema de tickets.
4. Una idea con `proyecto: []` durante meses es información: o le encontrás proyecto, o se descarta.

---

## Prompts, decisiones, aprendizajes

- **Prompt**: artefacto reusable, no un apunte de conversación. Lleva `para`, `modelo`, `estado` y **cuándo NO usarlo**. El límite es lo que evita que a los seis meses produzca basura.
- **Decisión**: el porqué de algo que atraviesa proyectos. No es changelog ni registro de tickets. Cuando una reemplaza a otra, la vieja pasa a `estado: reemplazada` con `reemplazada_por` — no se borra.
- **Aprendizaje**: síntoma → causa raíz → **cómo detectarlo la próxima vez**. Sin la última parte es un desahogo.

---

## Personas

| Campo            | Semántica                                                                             |
| ---------------- | ------------------------------------------------------------------------------------- |
| `rol`            | **Cargo**, no descripción de lo que hace en una reunión                               |
| `equipo`         | A qué equipo pertenece                                                                |
| `## Continuidad` | Quién queda a cargo en su ausencia. Va en el cuerpo: es contexto operativo, no un rol |

**Regla de inferencia:** la fuente preferida es directa (la persona, un documento). Si se deduce de lo que pasó en las reuniones, **se permite**, con dos condiciones:

1. La evidencia se cita en el cuerpo (cita textual o hecho verificable).
2. La nota queda `estado: revisar` hasta confirmarlo.

Un cargo inferido sin evidencia citada no se escribe.

---

## Links

Permitidos:

- Derivada → principal.
- Principal → proyecto, cada participante, el transcript.
- Persona → sus reuniones y dailies.
- Proyecto → sus reuniones, ideas, decisiones, prompts.
- Idea → proyecto (o ninguno), y la reunión donde nació.
- Prompt / decisión / aprendizaje → proyecto si aplica.

Prohibidos:

- Derivada ↔ derivada.
- Reunión ↔ reunión directo (se vinculan por `[[proyecto]]`).
- Idea ↔ idea, aprendizaje ↔ aprendizaje, prompt ↔ prompt.
- Links "porque sí" para poblar el grafo.

---

## Consultas

**Por rango** ("qué hizo el equipo del lunes a hoy"):

1. Filtrar por `tipo` y `fecha` en el frontmatter, no por nombre.
2. Leer derivadas (`Tareas`, `Decisiones`, `Blockers`) antes que las principales.
3. Abrir transcript solo si las notas no alcanzan — y decirlo.

**Por proyecto** ("pasame la idea que tuve para proyecto_generico_1"):

1. Filtrar por `proyecto` en el frontmatter. La nota no tiene por qué estar en una carpeta del proyecto.
2. Excluir `descartada` y `reemplazada` por defecto.
3. Ordenar por `fecha` descendente, devolver el título.
4. Sin coincidencia → decirlo. No completar con lo que "parece" del mismo tema.

---

## Estado del vault (2026-11-06)

| Carpeta             | Notas                  |
| ------------------- | ---------------------- |
| `00 - Inbox`        | 1                      |
| `10 - Reuniones`    | 17 (4 reuniones)       |
| `30 - Personas`     | 4                      |
| `40 - Proyectos`    | 2                      |
| `50 - Prompts`      | 1                      |
| `60 - Ideas`        | 0                      |
| `70 - Decisiones`   | 0                      |
| `80 - Aprendizajes` | 0                      |
| **Total**           | **25** (+ `AGENTS.md`) |

Links rotos: 0. Nombres duplicados: 0.

El vault **nunca se abrió en Obsidian** (no existe `.obsidian/`), así que no hay plugins. Cuando se abra, el plugin nativo **Bases** permite vistas por frontmatter sin instalar nada.
