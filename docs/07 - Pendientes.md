# Pendientes
> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

Lo que falta, ordenado por lo que bloquea.

---

## Antes de lanzar el barrido

| # | Tarea | Por qué |
|---|---|---|
| 1 | **Backup del vault** | 25 notas, gratis. Es lo único irreemplazable |
| 2 | **Resolver el par `2026-10-21 1057`** | Dos docs con nombre idéntico y sin marca de idioma: una nota pisa a la otra |
| 3 | **Mover las notas de `Workstream Generico` a `10 - Reuniones/Workstream Generico/`** | Quedaron en la raíz de `10 - Reuniones/`, contra el contrato `<proyecto>/` |

Backup:

```bash
cp -R "/Users/tu_usuario/Documents/Obsidian Vault" ~/Documents/backups/vault-$(date +%Y%m%d)   # macOS
cp -R "/home/tu_usuario/Documents/Obsidian Vault" ~/Documents/backups/vault-$(date +%Y%m%d)   # Linux
# En Windows: copia la carpeta del vault a tu carpeta de backups
```

---

## Barrido de reuniones

**17 reuniones pendientes** (de 2025-04 a 2026-10). En lotes de 5, de la más vieja a la más nueva.

```
Procesá las reuniones pendientes de Drive en lotes de 5, desde la más vieja.
Antes de escribir, consultá _sistema/procesados.json y salteá lo ya procesado.
No reescribas ninguna nota existente: si un doc de Drive cambió, preguntame.
Si un nombre choca con uno que ya existe, no sobrescribas: avisame.
```

Incluye `2026-09-29 14:01 — Sincronización de datos climáticos`, que ya tiene proyecto asignado y no debería generar preguntas.

---

## Decisiones abiertas

| Tema | Estado |
|---|---|
| **Cron** | Decidido: manual hasta estar convencido, después automático. Sin fecha |
| **Canal Telegram / Discord** | Pendiente. Requiere gateway corriendo + doc `/user-guide/messaging` |
| `dominios` en personas | Propuesto ("a quién le pregunto sobre X"). No aprobado |
| `equipo_generico` | Cargado como `equipo` de Marge, pero en la transcripción aparece como cliente ("algo de equipo_generico que nos estaban pidiendo"). Confirmar si es equipo o cliente |
| Rol de Lisa Simpson | `desarrollador` cargado por Bart, `estado: revisar` |
| Rol de Marge Simpson | `lider tecnico` deducido con evidencia, `estado: revisar` |
| Abrir el vault en Obsidian | Nunca se abrió: no hay `.obsidian/`. Al abrirlo, habilitar **Bases** para vistas por frontmatter |

---

## Mejoras posibles (no pedidas)

| Idea | Valor | Costo |
|---|---|---|
| Transcribir los 15 videos con Whisper | Recuperar el audio de 15 grabaciones (varias ya tienen nota de Gemini; el valor real es el verbatim cuando la transcripción embebida falta o está truncada) | Alto: lento, con errores propios |
| Procesar los 2 chats `.txt` | Marginal | Bajo |
| Chequeo de integridad automático | Detecta links rotos y duplicados antes de que duelan | Bajo — el script ya está en `05 - Errores` |
| Script de "estado del vault" | Cuántas notas, pendientes, últimas procesadas | Bajo |
| Sincronizar `MEMORY.md` con el ledger | Evitar que la memoria del perfil y el vault se contradigan | Medio |

---

## Preguntas sin responder

1. ¿Los videos de Meet se van a transcribir alguna vez, o se asume que sin Gemini Notes no hay nota?
2. ¿Las reuniones de hace un año (2025-04 a 2025-10) aportan algo, o se procesan solo las de los últimos meses?
3. ¿Los duplicados en inglés se borran de Drive en algún momento, o se dejan para que el ledger los saltee cada vez?
4. ¿Va a haber más de un vault si aparece un cliente confidencial? (La regla actual: separar por audiencia, no por tipo de nota).

---

## Lo que ya no es pendiente

- ✅ OAuth de Google Drive (autorizado, `LIVE_CHECK_OK`)
- ✅ Modelo funcionando (tu proveedor, con fallback)
- ✅ Estructura del vault y contrato (`AGENTS.md`)
- ✅ Skill `meet-notes` operativa y con carga automática verificada
- ✅ Piloto de 4 reuniones
- ✅ Taxonomía del cerebro (11 carpetas)
- ✅ Reorganización de los 13 archivos heredados
- ✅ Roles y equipos de las 4 personas