# Hechos estables del entorno — perfil notes

## Google Workspace / OAuth

- `google_token.json` debe existir en el perfil para acceder a Drive.
- Scopes requeridos: `drive`, `docs`, `gmail.readonly`, `gmail.send`, `gmail.modify`, `calendar`, `contacts.readonly`, `spreadsheets`, `documents`.
- Verificación: ejecutar `hermes -p notes setup.py --check-live` para confirmar que la API responde correctamente.
- Si no hay token: ejecutar `hermes -p notes setup.py --auth-url` y seguir el flujo de OAuth.

## Vault

- Path: definido por `OBSIDIAN_VAULT_PATH` en `.env`.
- Ledger de procesados: `_sistema/procesados.json`.
- Plantillas: `_sistema/plantillas/`.

## Modelo

- Cada usuario configura su propio proveedor y modelo en `config.yaml` o con `hermes model`.
- No hay un modelo predeterminado impuesto en este template.

## Última actualización

Fecha de instalación del perfil.
