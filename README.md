# SIGAIRBNB / Stay.pe - Arquitectura de Microservicios

Este repositorio contiene la versión basada en microservicios del sistema **SIGAIRBNB / Stay.pe**, desarrollado originalmente como una aplicación monolítica con Node.js, Express, React y SQL Server.

La arquitectura fue reorganizada para separar responsabilidades por dominio, usando servicios independientes, un API Gateway, un servicio de configuración centralizada y un registro de servicios similar a Eureka.

Además, el sistema puede desplegarse localmente de dos formas:

```txt
1. Docker Compose
2. Kubernetes local con Docker Desktop
```

---

## Arquitectura General

La arquitectura está compuesta por microservicios de infraestructura y microservicios de negocio.

```txt
SIGAIRBNB-Microservicios
│
├── config-service
├── registry-service
├── api-gateway
│
├── auth-service
├── catalog-service
├── booking-service
├── finance-service
│
├── config-repo
├── k8s
└── docker-compose.yml
```

---

## Microservicios de Infraestructura

### config-service

Equivale conceptualmente a un **Config Server**.

Su función es centralizar la configuración de rutas del sistema. El Gateway no tiene las rutas escritas directamente en su código, sino que las obtiene desde el archivo:

```txt
config-repo/gateway.json
```

Ejemplo de configuración:

```json
{
  "path": "/api/publicaciones",
  "service": "catalog-service"
}
```

Esto indica que toda petición que empiece con `/api/publicaciones` debe ser enviada al microservicio `catalog-service`.

Puerto:

```txt
8888
```

Ruta de prueba en Docker Compose:

```txt
GET http://localhost:8888/config/gateway
```

---

### registry-service

Equivale conceptualmente a **Eureka Server**.

Su función es registrar los microservicios activos y permitir que el Gateway consulte dónde se encuentra cada servicio.

Cuando un microservicio inicia, se registra automáticamente en el `registry-service`.

Ejemplo:

```json
{
  "name": "catalog-service",
  "host": "catalog-service",
  "port": 8082
}
```

Puerto:

```txt
8761
```

Ruta de prueba en Docker Compose:

```txt
GET http://localhost:8761/services
```

---

### api-gateway

Es la **entrada única** hacia todos los microservicios.

El frontend ya no consume directamente a cada servicio, sino que todas las peticiones entran por el API Gateway:

```txt
http://localhost:8080/api
```

El Gateway consulta el `config-service` para saber a qué microservicio pertenece cada ruta y luego consulta el `registry-service` para obtener el host y puerto real del servicio.

Puerto:

```txt
8080
```

Ejemplo:

```txt
GET http://localhost:8080/api/publicaciones
```

Flujo:

```txt
Frontend
   ↓
api-gateway
   ↓
registry-service
   ↓
catalog-service
```

---

## Microservicios de Negocio

### auth-service

Microservicio encargado de la autenticación, usuarios, perfil y notificaciones.

Maneja rutas como:

```txt
/api/auth
/api/perfil
/api/notificaciones
```

Responsabilidades principales:

```txt
Login
Registro
Verificación de correo
Recuperación de contraseña
Perfil de usuario
Notificaciones
Validación JWT
```

Puerto interno:

```txt
8081
```

Ejemplos:

```txt
POST http://localhost:8080/api/auth/login
GET  http://localhost:8080/api/perfil
GET  http://localhost:8080/api/notificaciones/contador/no-leidas
```

---

### catalog-service

Microservicio encargado del catálogo de inmuebles y publicaciones.

Maneja rutas como:

```txt
/api/edificios
/api/publicaciones
/api/disponibilidad
```

Responsabilidades principales:

```txt
Gestión de edificios
Gestión de inmuebles
Publicaciones públicas
Fotos de publicaciones
Disponibilidad
Bloqueos de disponibilidad
```

Puerto interno:

```txt
8082
```

Ejemplos:

```txt
GET http://localhost:8080/api/publicaciones
GET http://localhost:8080/api/edificios
GET http://localhost:8080/api/disponibilidad
```

---

### booking-service

Microservicio encargado de las reservas.

Maneja rutas como:

```txt
/api/reservas
```

Responsabilidades principales:

```txt
Solicitudes de reserva
Mis solicitudes
Gestión de solicitudes
Aprobación y rechazo de reservas
Vetting de inquilinos
Evaluaciones
Check-in
Check-out
Extensiones de reserva
Cancelaciones
Historial de eventos de reserva
```

Puerto interno:

```txt
8083
```

Ejemplos:

```txt
GET  http://localhost:8080/api/reservas/mis-solicitudes
GET  http://localhost:8080/api/reservas/gestion/solicitudes
POST http://localhost:8080/api/reservas/solicitudes
PATCH http://localhost:8080/api/reservas/gestion/solicitudes/:reserva_id/checkin
PATCH http://localhost:8080/api/reservas/gestion/solicitudes/:reserva_id/checkout
```

---

### finance-service

Microservicio encargado del dominio financiero del sistema. A diferencia de la
primera etapa de la migración, este servicio ya utiliza una base de datos
PostgreSQL independiente llamada `staype_finance_db`.

Maneja rutas como:

```txt
/api/conceptos-cobro
/api/recibos
/api/pagos
/api/mantenimiento
/api/ingresos-alquiler
/api/tarifas
/api/reportes
```

Responsabilidades principales:

```txt
Conceptos de cobro
Recibos digitales
Pagos online
Pagos pendientes
Historial de pagos
Gastos de mantenimiento
Ingresos por alquiler
Tarifas
IPC
Reportes financieros
Reportes de pagos y deudores
Dashboard de KPIs
```

El servicio almacena localmente bancos, cuentas, categorías, movimientos,
conceptos de cobro, recibos, pagos, índices IPC y el historial de tarifas.
Cuando necesita información que pertenece a otro dominio, la consulta mediante
clientes HTTP internos:

```txt
auth-service      → empresas administradas por el secretario
booking-service   → información de la reserva
catalog-service   → inmueble, publicación, renta actual y actualización de renta
```

Estas comunicaciones internas usan el header `x-gateway-secret` y tienen un
timeout de 10 segundos.

Puerto interno:

```txt
8084
```

Ejemplos:

```txt
GET  http://localhost:8080/api/recibos/test
GET  http://localhost:8080/api/conceptos-cobro
GET  http://localhost:8080/api/pagos/mis-pagos
GET  http://localhost:8080/api/reportes/financiero-mensual
POST http://localhost:8080/api/pagos/recibos/:recibo_id/pagar-online
```

---

## Puertos Utilizados

```txt
config-service     → 8888
registry-service   → 8761
api-gateway        → 8080
auth-service       → 8081
catalog-service    → 8082
booking-service    → 8083
finance-service    → 8084
```

En Docker Compose, solo se exponen hacia la máquina local:

```txt
config-service
registry-service
api-gateway
```

Los microservicios de negocio usan `expose`, por lo que solo son accesibles dentro de la red interna de Docker.

---

## Seguridad Interna entre Servicios

Los microservicios de negocio no deben ser consumidos directamente por el cliente.

Para eso se utiliza un middleware llamado:

```txt
validateGatewayRequest
```

Este middleware valida que la petición tenga el header:

```txt
x-gateway-secret
```

El API Gateway agrega este header automáticamente antes de reenviar la petición.

Ejemplo:

```js
proxyReq.setHeader('x-gateway-secret', GATEWAY_SECRET);
```

Si una petición intenta entrar directamente a un microservicio sin pasar por el Gateway, el servicio responde:

```json
{
  "message": "Acceso denegado. Debes ingresar mediante el API Gateway."
}
```

---

## Base de Datos

La migración de datos se realiza progresivamente por dominio. El estado actual
es el siguiente:

```txt
auth-service      → SQL Server local
catalog-service   → SQL Server local
booking-service   → MySQL 8, base staype_booking_db
finance-service   → PostgreSQL 16, base staype_finance_db
```

`finance-service` no realiza consultas directas a las tablas de Auth, Catalog o
Booking. Para obtener esos datos consume los endpoints internos de cada
microservicio.

Las tablas financieras principales son:

```txt
banco
categoria_movimiento
concepto_cobro
cuenta_bancaria
cuenta_cobro_inmueble
configuracion_cobro_inmueble
indice_ipc
tarifa_inmueble
recibo
recibo_detalle
pago
movimiento_bancario
```

El esquema PostgreSQL se encuentra en:

```txt
finance-service/scripts/finance_schema_postgres.sql
```

Los modelos de pagos, recibos, ingresos y mantenimiento utilizan transacciones
`BEGIN`, `COMMIT` y `ROLLBACK` para mantener consistentes los saldos y los
movimientos dentro de PostgreSQL.

---

## Variables de Entorno

Cada microservicio recibe su configuración mediante un archivo `.env` local o
mediante Secrets del entorno de despliegue. El README no incluye el contenido,
las claves ni los valores de esos archivos.

Los archivos `.env` contienen información sensible, no deben subirse al
repositorio y deben distribuirse mediante un canal seguro. Los servicios que
comparten mecanismos de autenticación interna deben recibir valores compatibles
desde el entorno, sin escribirlos directamente en la documentación o el código.

---

## Archivos `.env` requeridos

Cada integrante debe tener localmente estos archivos:

```txt
auth-service/.env
catalog-service/.env
booking-service/.env
finance-service/.env
```

Estos archivos son necesarios tanto para Docker Compose como para Kubernetes.

---

# Ejecución con Docker Compose

Docker Compose levanta dos bases de datos independientes:

```txt
booking-mysql      → host localhost:3307, contenedor 3306
finance-postgres   → host localhost:5433, contenedor 5432
```

Los microservicios usan los nombres internos `booking-mysql` y
`finance-postgres`; no deben usar `localhost` para comunicarse entre
contenedores.

## Construir y levantar todos los servicios

```bash
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\init-local.ps1
docker compose up -d --build
```

## Levantar sin reconstruir

```bash
docker compose up -d
```

## Detener los servicios

```bash
docker compose down
```

## Ver estado de los contenedores

```bash
docker compose ps
```

## Ver logs

```bash
docker compose logs -f
```

## Ver servicios registrados

```txt
http://localhost:8761/services
```

## Probar el Gateway

```txt
http://localhost:8080/health
```

## Probar finance-service por Gateway

```txt
http://localhost:8080/api/recibos/test
```

Respuesta esperada:

```json
{
  "message": "Finance Service funcionando correctamente",
  "service": "finance-service"
}
```

## Inicializar PostgreSQL financiero

El contenedor `finance-postgres` persiste los datos en el volumen
`finance_postgres_data`. El archivo Compose actual no ejecuta automáticamente
el esquema SQL, por lo que una base nueva debe inicializarse antes de probar las
rutas financieras.

El esquema requerido está en:

```txt
finance-service/scripts/finance_schema_postgres.sql
```

No se debe eliminar un volumen que contenga información necesaria. El comando
`docker compose down` conserva los datos, mientras que
`docker compose down -v` también elimina los volúmenes.

---

## Orden Conceptual de Arranque

Aunque Docker Compose automatiza el proceso, el orden lógico es:

```txt
1. config-service
2. registry-service
3. booking-mysql y finance-postgres
4. auth-service
5. catalog-service
6. booking-service
7. finance-service
8. api-gateway
```

El `config-service` debe estar disponible primero porque el Gateway obtiene de ahí sus rutas.

El `registry-service` debe estar disponible antes de los microservicios de negocio porque ellos se registran ahí al iniciar.

El `api-gateway` se encarga finalmente de enrutar las peticiones hacia los microservicios registrados.

---

# Despliegue local con Kubernetes

Desde PowerShell en Windows x64, abre Docker Desktop con contenedores Linux y Kubernetes habilitado. Usa un nodo local del contexto `docker-desktop`, Docker Compose v2 y `kubectl`. Si utilizas el motor WSL 2, habilita WSL 2 y la virtualización. Recomendamos 16 GB de RAM en la laptop y 8 GB disponibles para Docker. La primera compilación descarga imágenes, paquetes y el navegador que usa Finanzas para los PDF.

El despliegue genera un archivo `.env` local con claves aleatorias y crea la configuración de cada servicio desde su plantilla. Conserva estos archivos junto con los volúmenes y evita compartirlos. No necesitas instalar SQL Server, MySQL, PostgreSQL, Node.js ni ejecutar scripts SQL manualmente. Abre PowerShell en la carpeta que contiene `docker-compose.yml`.

~~~powershell
docker version
docker compose version
kubectl --context docker-desktop get nodes
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\deploy-k8s.ps1
~~~

Cuando el nodo esté en estado `Ready`, el script construye las imágenes y despliega los recursos en el namespace `staype`. Docker Compose solo construye las imágenes. Kubernetes administra los contenedores y sus volúmenes.

| Servicio | Motor en el clúster | Inicialización |
| --- | --- | --- |
| Identidad | SQL Server, `staype_auth_db` | El Job crea tablas, roles, perfiles, cuentas y permisos de aplicación. |
| Catálogo | SQL Server, `staype_catalog_db` | El mismo Job carga inmuebles y publicaciones en una base nueva. |
| Reservas | MySQL | El contenedor carga los scripts de reservas en su primer arranque. |
| Finanzas | PostgreSQL | El contenedor carga los scripts financieros en su primer arranque. |

Identidad y Catálogo usan bases separadas en `sqlserver:1433`. El Job de SQL Server debe terminar antes de continuar con los servicios. El despliegue verifica el registro de los cuatro servicios y prueba el acceso del administrador a través del frontend.

El script abre accesos locales con procesos de `kubectl port-forward` en segundo plano. Abre [la web](http://localhost:15173), [el estado del gateway](http://localhost:18080/health) o [el registro de servicios](http://localhost:18761/services). Si reinicias Docker Desktop, vuelve a ejecutar el script para renovar los accesos. Si los pods ya funcionan y solo necesitas recuperar los accesos, ejecuta el siguiente comando. Renueva los reenvíos de puertos de Staype sin reconstruir imágenes ni modificar las bases de datos.

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\deploy-k8s.ps1 -SoloAccesos
~~~

### Detener y volver a iniciar

Para cerrar los accesos locales y detener primero los servicios y luego las bases, ejecuta desde la carpeta del proyecto con Docker Desktop abierto:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\deploy-k8s.ps1 -Detener
~~~

Los deployments quedan con cero réplicas. Los datos se conservan en los tres volúmenes. Cuando termine, puedes cerrar Docker Desktop. Para volver a iniciar, abre Docker Desktop, espera a que Kubernetes esté listo y ejecuta:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\deploy-k8s.ps1
~~~

### Cuentas para la demostración local

| Correo | Rol | Uso |
| --- | --- | --- |
| admin@staype.test | ADMIN | Administración y reportes de la empresa 1 |
| cliente@staype.test | CLIENTE | Consulta de publicaciones y reservas |
| secretario@staype.test | SECRETARIO | Gestión de solicitudes de la empresa 1 |

La contraseña inicial de las tres cuentas es `DemoLocal2026!`. Son datos ficticios, con correo verificado y contraseñas almacenadas con bcrypt. El botón de demostración usa la cuenta de administración. Estas credenciales son públicas y solo sirven para desarrollo local. No expongas el entorno a Internet.

Los datos se conservan al repetir el comando de despliegue. No uses `-Reset` para una actualización normal porque elimina el namespace y sus volúmenes. La inicialización no copia usuarios ni datos privados de Azure. Las referencias históricas de otras bases pueden no tener un perfil de demostración. El envío de correo y la subida de imágenes siguen usando proveedores externos.

### Comprobaciones

Para verificar las tres cuentas iniciales y las respuestas HTTP de los cuatro microservicios, ejecuta el siguiente comando mientras conserves las claves de demostración.

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\test-k8s.ps1
~~~

Consulta el estado y los registros del despliegue con estos comandos.

~~~powershell
kubectl --context docker-desktop get pods,svc,pvc -n staype
kubectl --context docker-desktop logs -n staype job/sqlserver-init
kubectl --context docker-desktop logs -n staype deployment/auth-service --tail=30
~~~

El Job `sqlserver-init` debe indicar `Completed`. Los demás pods deben aparecer como `Running` y `1/1`. Si un pod no arranca, revisa `kubectl --context docker-desktop get events -n staype --sort-by=.metadata.creationTimestamp`. Para reconstruir y actualizar, repite el comando de despliegue.

# Integración con Frontend

El frontend debe apuntar al API Gateway. En Docker Compose el Gateway se
encuentra en `http://localhost:8080/api`; con el `port-forward` documentado para
Kubernetes se encuentra en `http://localhost:18080/api`. La forma de inyectar
esa configuración en el frontend debe mantenerse fuera del repositorio y de
este README.

De esta forma, el frontend no necesita saber qué microservicio atiende cada ruta.

Ejemplo:

```txt
/api/auth/login           → auth-service
/api/publicaciones        → catalog-service
/api/reservas             → booking-service
/api/pagos                → finance-service
```

---

# Ejemplo de Trazabilidad

## Consulta de publicaciones

```txt
GET http://localhost:8080/api/publicaciones
```

Flujo:

```txt
Frontend
   ↓
api-gateway
   ↓
config-service indica que /api/publicaciones pertenece a catalog-service
   ↓
registry-service indica que catalog-service está en catalog-service:8082
   ↓
catalog-service
   ↓
SQL Server
```

---

## Login

```txt
POST http://localhost:8080/api/auth/login
```

Flujo:

```txt
Frontend
   ↓
api-gateway
   ↓
auth-service
   ↓
SQL Server
   ↓
JWT
```

---

## Reservas

```txt
GET http://localhost:8080/api/reservas/mis-solicitudes
```

Flujo:

```txt
Frontend
   ↓
api-gateway
   ↓
booking-service
   ↓
Validación JWT
   ↓
MySQL 8 / staype_booking_db
```

---

## Pagos

```txt
GET http://localhost:8080/api/pagos/mis-pagos
```

Flujo:

```txt
Frontend
   ↓
api-gateway
   ↓
finance-service
   ↓
Validación JWT
   ↓
PostgreSQL 16 / staype_finance_db
```

Para completar recibos y pagos, `finance-service` puede consultar por HTTP la
reserva en `booking-service` y el inmueble o publicación en `catalog-service`.
Los saldos, recibos, pagos y movimientos permanecen en PostgreSQL financiero.

---

# Pruebas Básicas

## Config Service

```txt
GET http://localhost:8888/health
GET http://localhost:8888/config/gateway
```

## Registry Service

Docker Compose:

```txt
GET http://localhost:8761/health
GET http://localhost:8761/services
```

Kubernetes con port-forward:

```txt
GET http://localhost:18761/services
```

## API Gateway

Docker Compose:

```txt
GET http://localhost:8080/health
```

Kubernetes con port-forward:

```txt
GET http://localhost:18080/health
```

## Auth Service

Docker Compose:

```txt
POST http://localhost:8080/api/auth/login
GET  http://localhost:8080/api/perfil
```

Kubernetes con port-forward:

```txt
POST http://localhost:18080/api/auth/login
GET  http://localhost:18080/api/perfil
```

## Catalog Service

Docker Compose:

```txt
GET http://localhost:8080/api/publicaciones
GET http://localhost:8080/api/edificios
```

Kubernetes con port-forward:

```txt
GET http://localhost:18080/api/publicaciones
GET http://localhost:18080/api/edificios
```

## Booking Service

Docker Compose:

```txt
GET http://localhost:8080/api/reservas/mis-solicitudes
GET http://localhost:8080/api/reservas/gestion/solicitudes
```

Kubernetes con port-forward:

```txt
GET http://localhost:18080/api/reservas/mis-solicitudes
GET http://localhost:18080/api/reservas/gestion/solicitudes
```

## Finance Service

Docker Compose:

```txt
GET http://localhost:8080/api/recibos/test
GET http://localhost:8080/api/pagos/mis-pagos
GET http://localhost:8080/api/reportes/financiero-mensual
```

Kubernetes con port-forward:

```txt
GET http://localhost:18080/api/recibos/test
GET http://localhost:18080/api/pagos/mis-pagos
GET http://localhost:18080/api/reportes/financiero-mensual
```

---

# Resumen de la Arquitectura

```txt
Frontend React
   ↓
API Gateway
   ↓
┌──────────────────────┬──────────────────────┬──────────────────────┬──────────────────────┐
│ auth-service          │ catalog-service       │ booking-service       │ finance-service       │
│ Login                 │ Publicaciones         │ Reservas              │ Pagos                 │
│ Perfil                │ Edificios             │ Check-in/out          │ Recibos               │
│ Notificaciones        │ Disponibilidad        │ Extensiones           │ Reportes              │
└──────────────────────┴──────────────────────┴──────────────────────┴──────────────────────┘
   ↓
auth/catalog → SQL Server local
booking      → MySQL 8
finance      → PostgreSQL 16
```

---

# Estado Final

Con esta arquitectura, el sistema queda dividido por responsabilidades:

```txt
auth-service      → identidad, usuarios y notificaciones
catalog-service   → catálogo de inmuebles, publicaciones y disponibilidad
booking-service   → reservas, vetting, check-in, check-out y extensiones
finance-service   → conceptos, recibos, pagos, movimientos, tarifas y reportes en PostgreSQL
```

El `api-gateway` centraliza el acceso, el `registry-service` mantiene el registro de servicios activos y el `config-service` centraliza la configuración de rutas.

Además, el sistema puede ejecutarse localmente mediante:

```txt
Docker Compose
Kubernetes local
```

Esta estructura permite escalar, mantener y desplegar cada módulo de forma más independiente.
