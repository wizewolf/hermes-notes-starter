# Errores y soluciones
> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

Todo lo que falló al menos una vez, con su causa y su fix.

---

## Tabla rápida

| Síntoma | Causa | Solución |
|---|---|---|
| `NOT_AUTHENTICATED` | No hay token en el perfil | Rehacer el OAuth (abajo) |
| El redirect a `http://localhost:1` da error después de autorizar | Es esperado: no hay servidor escuchando | Copiar la URL completa de la barra y pasarla a `--auth-code` |
| `403: access_denied` al autorizar | La cuenta no es test user del proyecto OAuth | Agregarla en la consola de tu proyecto OAuth |
| `403 insufficientPermissions` al llamar Drive | Token sin scope `drive` | `--revoke` y reautorizar |
| `No LLM provider configured` | El `.env` del perfil sombrea el global y está incompleto | Copiar el `.env` global completo y agregar solo las variables propias |
| Los scripts leen credenciales del perfil equivocado | Falta `HERMES_HOME` explícito | `export HERMES_HOME=~/.hermes/profiles/notes` (macOS/Linux) o ruta equivalente en Windows |
| `Run this script in the Hermes environment` | Falta `PYTHONPATH` para importar `pm` | `PYTHONPATH=~/.hermes/hermes-agent` (macOS/Linux) o ruta equivalente en Windows |
| `404 Function not found for account` | El modelo no está habilitado en esa cuenta | Cambiar de modelo (ver abajo) |
| El agente cuelga 90 s y no responde | Modelo demasiado grande para la cuenta | Usar un modelo a tu elección o el fallback configurado |
| Doc vacío al exportar | La reunión duró 15 s y no hubo conversación | No generar nota; registrar en el ledger |
| `Connection refused` a `falkordb.sock` al indexar | Proceso interrumpido previamente | Reintentar la indexación |
| `[[Proyecto A]]` apunta a la nota equivocada | Dos archivos con el mismo nombre en el vault | Borrar o renombrar el duplicado |

---

## OAuth de Google, paso a paso

```bash
cd ~/.hermes/profiles/notes/skills/productivity/google-workspace
export HERMES_HOME=~/.hermes/profiles/notes   # macOS/Linux; usa tu ruta de usuario en Windows
export PYTHONPATH=~/.hermes/hermes-agent      # solo para setup.py
PY=~/.hermes/hermes-agent/venv/bin/python

# 1. Generar la URL (solo la imprime)
$PY scripts/setup.py --auth-url

# 2. Abrir la URL, autorizar con la cuenta correcta.
#    Google redirige a http://localhost:1/?state=...&code=...
#    Eso da error en el navegador: es normal. Copiar la URL completa.

# 3. Canjear
$PY scripts/setup.py --auth-code '<url completa entre comillas simples>'

# 4. Verificar contra la API real
$PY scripts/setup.py --check-live
# esperado: LIVE_CHECK_OK

# 5. Permisos del token
chmod 600 ~/.hermes/profiles/notes/google_token.json
```

En Windows, reemplaza `~/.hermes/...` por la ruta equivalente de tu carpeta de usuario (ej. `C:\Users\tu_usuario\.hermes\...`).

Errores frecuentes en este flujo:

- **`access_denied`**: la cuenta usada no está autorizada como test user en el proyecto OAuth.
- **`invalid_grant`**: el código ya se usó o expiró (duran minutos). Regenerar la URL.
- **La URL tiene `&` y `%20`**: va entre **comillas simples**, si no el shell la parte.

---

## Modelos que no funcionan (ejemplos informativos)

| Modelo | Resultado real (ejemplo) |
|---|---|
| `modelo_desconocido-xyz` | 404 "Function not found for account" |
| `modelo_muy_grande-abc` | Timeout a los 90 s |
| `tu_modelo_preferido` | ✅ OK — es el default |
| `modelo_fallback` | ✅ OK — es el fallback |

Probar un modelo sin tocar la config:

```bash
hermes -p notes -m <modelo> -z "respondé OK"
```

---

## Trampas (no son errores, pero muerden)

### 1. El contexto no da para "procesá todas"

17 reuniones con transcripciones de 100 KB no entran en una sesión. El agente compacta a mitad de camino y escribe notas superficiales que **parecen** completas.

**Siempre en lotes de 5.** No es prudencia excesiva, es la diferencia entre 17 notas buenas y 17 notas que hay que rehacer.

### 2. La nota de Gemini puede mentir sobre la duración

Caso real: la nota de una reunión decía "transcripción de 5 segundos", y el doc `Transcript 2` de esa misma reunión tenía 23 minutos.

**Comparar contenido, no confiar en la nota.**

### 3. `modifiedTime` es la única protección

El ledger usa `<file_id>:<modifiedTime>`. Si el doc se toca en Drive, el `modifiedTime` cambia y la reunión se considera nueva. El agente debe **preguntar antes de reescribir**, pero si no se le dice explícitamente, puede regenerar la nota y pisar la curaduría manual.

**Protegerlo en la instrucción**: "no reescribas lo existente; si un doc cambió, preguntame".

### 4. Los participantes vienen concatenados

La línea `Invitado` de Gemini no separa con comas:

```
Invitado Cosme Fulanito Homero Simpson elbarto@simpson.com
```

Resolver con: los corchetes de `Próximos pasos` + el roster de `30 - Personas/`. Un email se mapea al nombre que aparece en los corchetes. Si no se puede, `participantes: []` + `estado: revisar`.

### 5. Nombres neutros y colisiones

16 de 26 notas se llaman `Meeting started <fecha>`: no hay tema. Se resuelven con nombre neutro `Reunion sin titulo`, que incluye fecha y hora — pero si dos reuniones comparten fecha **y** hora, colisionan.

Verificado: hay 3 pares con fecha/hora repetida. Dos son English/Spanish (dedupe, inofensivos). Uno **no**: `2026-10-21 1057`, dos docs con nombre idéntico sin marca de idioma. Riesgo de que una nota pise a la otra.

### 6. Nombres duplicados rompen los links

`Proyecto_A.md` (vacío, en la raíz) y `40 - Proyectos/Proyecto_A.md` hacían ambigua la resolución de `[[Proyecto A]]`. Se detectó porque un chequeo de integridad marcó links rotos en notas viejas.

**Chequeo preventivo:**

```python
import re, pathlib, collections
root = pathlib.Path('/Users/tu_usuario/Documents/Obsidian Vault')  # macOS; usa tu ruta en Linux/Windows
md = [p for p in root.rglob('*.md') if '_sistema' not in p.parts and p.name != 'AGENTS.md']
names = {p.stem for p in root.rglob('*') if p.suffix in ('.md', '.txt')}
bad = [(p.name, l) for p in md for l in re.findall(r'\[\[([^\]|#]+)', p.read_text()) if l not in names]
dup = [n for n, c in collections.Counter(p.stem for p in md).items() if c > 1]
print(f"links rotos: {len(bad)} | duplicados: {len(dup)}")
```

### 7. `config rules.md` no lo carga Hermes

Los context files reales son `SOUL.md`, `.hermes.md` / `HERMES.md`, `AGENTS.md`, `CLAUDE.md`, `.cursorrules`. `config rules.md` es documentación para humanos.

### 8. Editar a mano desincroniza el frontmatter

Pasó: el frontmatter de una persona decía `rol: desarrollador` y el cuerpo `sin_datos`.

Por eso el cuerpo de `## Rol` lleva una sola línea, y todo lo demás se reconstruye filtrando.

### 9. Las "transcripciones" viejas son PDFs

`otro_perfil/google-meet/transcripts/` contiene PDFs exportados de Gemini Notes, no texto. Sin `pdftotext` ni `pypdf` disponibles. Decisión: no procesar PDFs, no instalar poppler.

---

## Diagnóstico general

```bash
hermes -p notes status          # estado de componentes
hermes -p notes doctor          # chequeo de configuración y dependencias
hermes -p notes logs            # últimas 50 líneas
hermes -p notes logs errors     # solo errores
hermes -p notes dump            # resumen completo para debug
```