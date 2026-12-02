# Instrucciones de uso
> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

Cómo se le pide trabajo al perfil `notes` y qué esperar de cada pedido.

---

## El comando

```bash
hermes -p notes chat
```

`-p notes` aísla el perfil: home, credenciales, memoria, modelo y sesiones. No toca otros perfiles de Hermes.

El perfil tiene el directorio de trabajo fijado en el vault (`terminal.cwd`), así que las notas caen siempre en el lugar correcto sin importar desde dónde se lance.

### Dos modos

| Modo | Comando | Cuándo |
|---|---|---|
| Interactivo | `hermes -p notes chat` | **Recomendado.** El agente pregunta lo que no puede resolver |
| One-shot | `hermes -p notes -z "..."` | Tareas ya definidas, sin ambigüedad. No hay a quién preguntar |

La diferencia importa: si falta el proyecto, el agente **pregunta** en lugar de adivinar. En modo one-shot se queda sin salida.

---

## Flujos

### 1. Reunión nueva

```
Hay una meet nueva en la carpeta, del proyecto <proyecto>. Procesala.
```

Lo que hace: consulta el ledger → encuentra lo nuevo → descarga → clasifica → escribe → registra.

**Te va a preguntar solo el proyecto** si no se lo decís. Es el único dato que la fuente no trae.

### 2. Daily

```
La daily de hoy ya está en la carpeta. Procesala.
```

Cambia el formato: nota principal con tabla por integrante + una derivada por persona con las cuatro secciones fijas (Decisión, Update de ticket, Próximos pasos, Blockers).

### 3. Consulta por rango de fechas

```
¿Qué hizo el equipo entre el 22 y el 30 de septiembre? Usá las derivadas, no los transcripts.
```

Filtra por `fecha` en el frontmatter, lee `Tareas` / `Decisiones` / `Blockers` antes que las principales.

### 4. Consulta por proyecto

```
Pasame las ideas que tuve para proyecto_generico.
Qué decidimos sobre el modelo de datos.
```

Filtra por `proyecto` en el frontmatter, no por carpeta. Excluye `descartada` y `reemplazada` salvo que se pidan.

### 5. Guardar una idea

```
Guardá esta idea: "<una frase>" para <proyecto>.
```

Se escribe directo en `60 - Ideas/` como `semilla`. **No pasa por el inbox.**

Si todavía no tiene proyecto: `proyecto: []`. No se fuerza.

### 6. Guardar un prompt

```
Guardá este prompt en 50 - Prompts/: sirve para <para qué>.
```

Lleva `para`, `modelo`, `estado` y —lo más importante— **cuándo NO usarlo**.

### 7. Decisión o aprendizaje

```
Guardá esta decisión: <qué se decidió> y por qué <el criterio>.
Guardá este aprendizaje: <síntoma> era <causa>, y se detecta <cómo>.
```

---

## Cómo pedir bien

| Sí | No | Por qué |
|---|---|---|
| "Procesá lo nuevo" | "Procesá todas" | 17 reuniones no entran en una sesión: el agente compacta y escribe notas superficiales |
| "Del proyecto Proyecto A" | Dejar que lo adivine | Pregunta igual, es un turno perdido |
| Lotes de 5 | Todo junto | Puntos de control y revisión |
| "No reescribas lo existente" | (omitirlo) | Protege las notas ya curadas |

### Instrucción para un barrido

```
Procesá las reuniones pendientes de Drive en lotes de 5, desde la más vieja.
Antes de escribir, consultá _sistema/procesados.json y salteá lo ya procesado.
No reescribas ninguna nota existente: si un doc de Drive cambió, preguntame.
Si un nombre choca con uno que ya existe, no sobrescribas: avisame.
```

---

## Qué esperar

- **El doc de Gemini tarda unos minutos** en aparecer después de la reunión. Si pedís enseguida, la respuesta correcta es "no hay nada nuevo".
- **No toda reunión genera material.** Si no se grabó ni se transcribió, no hay fuente y no hay nota.
- **Repetir el pedido es seguro.** El ledger por `file_id:modifiedTime` lo hace idempotente. Si el doc cambió en Drive, el agente pregunta antes de reescribir.
- **Tiempo de respuesta:** un pedido simple (¿qué skill usás?) tarda ~10 segundos. Una reunión completa puede tardar minutos: descarga, lee 100 KB y escribe 5 notas.

---

## Ver qué hizo

```bash
hermes -p notes sessions list     # sesiones anteriores
hermes -p notes logs              # últimas 50 líneas del log
hermes -p notes logs -f           # en vivo
```

---

## Edición manual del vault

Las notas se pueden editar a mano. **Condición: el frontmatter tiene que seguir siendo válido.**

Riesgo real: el cuerpo y el frontmatter se desincronizan. Pasó con la nota de Cosme Fulanito — el frontmatter decía `rol: desarrollador` y el cuerpo `sin_datos`.

Por eso el cuerpo lleva **una sola línea** en las secciones que duplican frontmatter (`## Rol`). Todo lo demás se reconstruye filtrando.

---

## Informes de reuniones y dailies

El perfil `notes` puede leer las notas ya procesadas en el vault y armarte un informe listo para enviar a un compañero.

### Frases para copiar y pegar

**Informe completo de una reunión**
```
Hacé un informe detallado de la reunión del 2026-09-22 11:00 del proyecto Proyecto A. Incluí participantes, resumen, decisiones, tareas, próximos pasos y blockers.
```

**Para un compañero que no estuvo**
```
Resumí la reunión de ayer del proyecto Proyecto A para un compañero que no asistió. Pasame quién participó, qué se decidió y qué tareas quedaron asignadas.
```

**Informe de una daily**
```
Hacé un informe detallado de la daily del 2026-09-25 13:34. Incluí participantes, decisiones, tareas, próximos pasos y blockers.
```

**Solo decisiones y tareas**
```
¿Qué decisiones se tomaron y qué tareas quedaron en la reunión de 2026-09-25 16:06? Formato corto.
```

**Si no sabés la fecha exacta**
```
¿Cuáles fueron las últimas reuniones de Proyecto A? Pasame un resumen de cada una con fecha, participantes y decisiones principales.
```

### Qué vas a recibir

Hermes lee la nota principal y sus derivadas (`Temas`, `Decisiones`, `Tareas`, `Próximos pasos`, `Blockers`) y te arma algo como:

```
Reunión: Sincronización de datos climáticos — 2026-09-22 11:00
Proyecto: [[proyecto_generico_1]]
Participantes: Homero Simpson (líder), Bart Simpson, Lisa Simpson

Resumen: Se coordinó la implementación del schema multi-tenant en PostgreSQL.

Decisiones:
- Schema dedicado proyecto_generico_1; public queda vacío.

Tareas asignadas:
- Bart: configurar Horizon (pendiente: acceso a staging).

Blockers:
- Bart: sin acceso al servidor de staging.

Transcript: 90 - Transcripts/proyecto_generico_1/2026-09-22_1100 - Sincronizacion sobre datos climáticos.txt
```

---

## Lo que el agente NO hace

- No commitea, no pushea, no toca repositorios.
- No borra notas sin pedido explícito.
- No procesa videos ni PDFs (solo Google Docs).
- No escribe fuera del vault.
- No inventa participantes, proyectos ni títulos.