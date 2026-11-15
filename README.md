# SportX Chile — Backend

API REST de SportX Chile, tienda en línea de artículos deportivos (DSY1104 Desarrollo Fullstack II, DuocUC).

Frontend: https://github.com/theking-cc/sportx-chile-frontend

## Tecnologías

Java 21 · Spring Boot 4.1 (Web MVC, Data JPA, Security, Validation) · JWT (OAuth2 Resource Server) · BCrypt · MariaDB · springdoc-openapi 3.2 (Swagger) · Transbank Webpay Plus · Google Identity Services.

## Requisitos

- JDK 21
- MariaDB 10.4 o superior (por ejemplo, XAMPP) con la base `sportx_db_v2`

## Base de datos

1. Crea la base `sportx_db_v2` e importa el respaldo del proyecto.
2. Aplica las migraciones (solo agregan columnas y tablas; no borran datos):
   ```powershell
   mysql -u root -p sportx_db_v2 < src/main/resources/db/migraciones/V2__google_auth.sql
   mysql -u root -p sportx_db_v2 < src/main/resources/db/migraciones/V3__pagos_webpay.sql
   ```
   El usuario y la contraseña de la base están en `src/main/resources/application.properties`.

## Ejecutar

```powershell
$env:SPORTX_JWT_SECRET = "<clave Base64 de 32 bytes o más>"
.\mvnw.cmd spring-boot:run
```

Queda disponible en http://localhost:8080.

| Variable | Uso |
|---|---|
| `SPORTX_JWT_SECRET` | Obligatoria. Firma los tokens JWT |
| `SERVER_PORT` | Puerto (por defecto 8080) |
| `FRONTEND_URL` | URL del frontend; Webpay vuelve a `FRONTEND_URL/api/v1/pagos/webpay/retorno` |
| `WEBPAY_AMBIENTE` | `integracion` (por defecto, pruebas de Transbank), `produccion` o `simulado` |
| `GOOGLE_CLIENT_ID` | Opcional. Habilita el inicio de sesión con Google |
| `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` | Base de datos (por defecto MariaDB local `sportx_db_v2`, usuario `root`) |
| `SPORTX_DB_INIT` | `always` crea las tablas que falten y carga los datos base (`src/main/resources/db/init`) |
| `BACKEND_URL` | URL pública del backend, para el retorno de Webpay (por defecto igual a `FRONTEND_URL`) |

## Despliegue en la nube

- `Dockerfile`: imagen del backend (Java 21), ajustada a instancias de 512 MB.
- `render.yaml`: backend como servicio Docker y frontend como sitio estático en Render.
- Base de datos: cualquier MySQL/MariaDB administrado (por ejemplo, TiDB Cloud Starter). Con `SPORTX_DB_INIT=always` el backend crea el esquema y los datos base al iniciar.

## Documentación de la API

- Swagger UI: http://localhost:8080/swagger-ui.html (botón **Authorize** → pega el token de `POST /api/v1/auth/login`)
- OpenAPI: http://localhost:8080/v3/api-docs

Todas las rutas están versionadas bajo `/api/v1`.

| Endpoint | Acceso |
|---|---|
| `POST /api/v1/auth/login`, `/registro`, `/google`, `/google/registro` | Público |
| `GET /api/v1/productos`, `/categorias`, `/comunas`; `POST /api/v1/mensajes` | Público |
| `/api/v1/carrito/**`, `POST /api/v1/ordenes`, `GET /api/v1/ordenes/mias`, `POST /api/v1/pagos/webpay/iniciar` | Cliente |
| `GET /api/v1/ordenes`, `GET /api/v1/ordenes/{id}` | Administrador, Vendedor |
| `PATCH /api/v1/ordenes/{id}/estado`, `GET /api/v1/mensajes`, escritura de productos y categorías, `/api/v1/usuarios/**` | Administrador |
| `GET/PUT /api/v1/usuarios/me` | Cualquier usuario con sesión |

## Roles

- **Administrador:** acceso total.
- **Vendedor:** ve la lista y el detalle de productos y de órdenes; nada más.
- **Cliente:** solo la tienda.

Sin token la API responde 401; con un rol no autorizado, 403.

## Pruebas

```powershell
.\mvnw.cmd test
```

No necesitan base de datos:
- `OrdenServiceTest`: reserva de stock, cupones, estados y reposición de stock.
- `PagoServiceTest`: pago aprobado, rechazado, anulado, expirado, monto alterado y retorno repetido.
- `SeguridadRolesTest`: permisos por rol con MockMvc.

La prueba de contexto contra MariaDB se activa con `SPORTX_DB_TESTS=true`.

## Documentación de la entrega

En `docs/`: ERS final, documento de APIs e integración, planilla de APIs y manual de usuario.
