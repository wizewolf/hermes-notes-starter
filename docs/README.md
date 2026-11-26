# Hermes Notes — documentación operativa
> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

Perfil de Hermes que convierte material de Google Meet en notas de Obsidian, y el vault donde esas notas viven.

Última actualización: **2026-11-06**

---

## Índice

| Archivo | Qué contiene |
|---|---|
| `01 - Instrucciones.md` | Cómo se usa. Comandos exactos, flujos y frases para copiar. |
| `02 - Arquitectura.md` | Cómo está armado: perfil, modelo, credenciales, skills, rutas. |
| `03 - Pipeline.md` | Las 6 etapas de `meet-notes`, fuentes reales y reglas de deduplicación. |
| `04 - Taxonomia del vault.md` | Las 11 carpetas, el frontmatter, el ciclo de vida de las ideas y los links permitidos. |
| `05 - Errores y soluciones.md` | Todo lo que falló alguna vez y cómo se resolvió. |
| `06 - Registro.md` | Bitácora: qué se hizo, cuándo y por qué. |
| `07 - Pendientes.md` | Lo que falta y las decisiones que quedaron abiertas. |

---

## En 30 segundos

```bash
hermes -p notes chat
```

> "Hay una meet nueva en la carpeta, del proyecto proyecto_generico. Procesala."

Eso es todo. El agente escanea Drive, saltea lo que ya procesó y escribe las notas en el vault.

---

## Rutas clave

| Qué | Dónde |
|---|---|
| Perfil de Hermes | `/Users/tu_usuario/.hermes/profiles/notes` (macOS)<br>`/home/tu_usuario/.hermes/profiles/notes` (Linux)<br>`C:\Users\tu_usuario\.hermes\profiles\notes` (Windows) |
| Vault de Obsidian | `/Users/tu_usuario/Documents/Obsidian Vault` (macOS)<br>`/home/tu_usuario/Documents/Obsidian Vault` (Linux)<br>`C:\Users\tu_usuario\Documents\Obsidian Vault` (Windows) |
| Contrato de notas | `<vault>/AGENTS.md` |
| Skill del pipeline | `~/.hermes/profiles/notes/skills/note-taking/meet-notes` |
| Ledger de procesados | `<vault>/_sistema/procesados.json` |
| Carpeta de Drive | `ID_de_carpeta_de_Drive` (nombre: "Google Meet") |
| Token de Google | `~/.hermes/profiles/notes/google_token.json` (permisos 600) |

---

## Estado al 2026-11-06

| Métrica | Valor |
|---|---|
| Notas en el vault | 25 (+ `AGENTS.md`) |
| Reuniones procesadas | 4 |
| Reuniones pendientes | 17 |
| Links rotos | 0 |
| Ledger | 7 entradas |
| Plantillas | 15 |
| Cron | **no configurado** (decisión: manual hasta estar convencido) |

---

## Reglas que no se negocian

1. **El cron no existe todavía.** Todo se dispara a mano.
2. **Nunca se procesa "todo" de una.** Lotes de 5: 17 reuniones con transcripciones de 100 KB no entran en una sesión.
3. **El vault es lo único irreemplazable.** Las fuentes están en Drive y se regeneran; las notas curadas no.
4. **Nada se inventa.** Si la fuente no lo dice, no va. Sin datos → `sin_datos`.

---

## Si algo se rompe

1. `05 - Errores y soluciones.md` — el 90% de los fallos está ahí.
2. `hermes -p notes logs` — últimas 50 líneas del log del perfil.
3. Verificar credenciales: `setup.py --check` en la skill `google-workspace`.