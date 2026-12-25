# Contrato de la API

Reglas de comunicación entre el back y sus clientes (mobile y web).

## Formato

- JSON en UTF-8, con `Content-Type: application/json` y campos en `camelCase`.
- Fechas en ISO 8601, UTC y sin fracciones de segundo: `2026-12-25T15:30:00Z`.

## Éxito

`200` o `201` con el dato directo, sin envoltorio:

```json
{ "id": "7F0C1C52-3B5E-4B0E-9B0E-0A4C2F1D9A11", "name": "Rocky" }
```

Las listas paginadas incluyen el total de elementos de todas las páginas:

```json
{ "items": [], "total": 120 }
```

## Error

Status `4xx` o `5xx` con `ProblemDetails` (RFC 9457) más el campo `code`:

```json
{
  "title": "Invalid data",
  "status": 400,
  "code": "validation_failed",
  "errors": { "name": ["required"] }
}
```

| Campo | Obligatorio | Uso |
|---|---|---|
| `title` | Sí | Resumen para desarrolladores y logs |
| `status` | Sí | El mismo status HTTP |
| `code` | En errores propios de la API | Código estable que el cliente traduce |
| `detail` | No | Explicación para desarrolladores y logs |
| `errors` | En validaciones | Códigos por campo |

- Un `code` publicado no se renombra.
- Ante un `code` ausente o desconocido, el cliente muestra un mensaje genérico.

## Idiomas

- El cliente traduce la interfaz y los errores.
- El back traduce el contenido de la base de datos, según `Accept-Language`, y los correos.

## Autenticación

1. La app obtiene un ID token del proveedor (Google, Apple).
2. Lo envía a `POST /auth/sessions`:

   ```json
   { "provider": "google", "idToken": "…" }
   ```

3. El back valida la firma, el emisor, la audiencia y la expiración del ID token, y responde con un token propio:

   ```json
   { "accessToken": "…" }
   ```

4. Las demás peticiones llevan `Authorization: Bearer <accessToken>`. El ID token del proveedor no se usa como token de la API.

## Por definir

- Duración del `accessToken` y su renovación.
- Parámetros de paginación.
- Respuestas sin contenido (`204`).
