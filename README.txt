API REST – GESTIÓN DE TAREAS

API REST desarrollada en Java con Spring Boot para la gestión de tareas (Task), con autenticación basada en JWT, persistencia en PostgreSQL y migraciones controladas con Flyway.
El proyecto cumple los requisitos de autenticación, CRUD de tareas, paginación, manejo de errores HTTP y configuración de base de datos usando Docker.

//////////////////////////////
TECNOLOGÍAS UTILIZADAS

Java 17
Spring Boot 3.2.5
Spring Web
Spring Data JPA
Spring Security
JWT (jjwt 0.11.5)
PostgreSQL 15
Flyway (migraciones de base de datos)
Docker & Docker Compose
Maven

////////////////////////////
ARQUITECTURA GENERAL

-Autenticación JWT sin sesiones (stateless).
-Filtro JwtFilter para validar tokens en cada request.
-Usuario inicial creado automáticamente al arrancar la aplicación.
-CRUD completo de la entidad Task.
-Paginación real usando Pageable.
-Manejo centralizado de errores con @RestControllerAdvice

//////////////////////////////
ENDPOINT REQUERIDO

POST /auth/login

-Autenticación basada en JWT
-Contraseñas almacenadas con BCrypt
-Expiración del token configurable
-Usuario inicial creado automáticamente
-Usuario inicial (seed automático)
-Al iniciar la aplicación, se crea automáticamente el siguiente usuario si no existe en la base de datos:

"username": "admin",
"password": "admin123"

El usuario se crea mediante DataInitializer y se guarda en la base de datos

/////////////////////////////
VARIABLES DE ENTORNO

Archivo application.yaml:

spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/API-REST
    username: postgres
    password: 123
  jpa:
    hibernate:
      ddl-auto: validate
    show-sql: true
  flyway:
    enabled: true

jwt:
  secret: super-secret-key-super-secret-key-super-secret-key
  expiration: 3600000 # 1 hora
------------------------------------------------------
Las variables de conexión y JWT pueden configurarse
mediante variables de entorno si se desea:

SPRING_DATASOURCE_URL
SPRING_DATASOURCE_USERNAME
SPRING_DATASOURCE_PASSWORD
JWT_SECRET
JWT_EXPIRATION

//////////////////////////////
LEVANTAR POSTGRESQL CON DOCKER

Archivo docker-compose.yml:

services:
  postgres:
    image: postgres:15
    container_name: api-rest-postgres
    restart: unless-stopped
    ports:
      - "5432:5432"
    environment:
      POSTGRES_DB: API-REST
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: 123
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
-----------------------------
comandos:
docker-compose up -d
docker ps

////////////////////////////
MIGRACIONES (FLYWAY)

Las migraciones se encuentran en la ruta:
src/main/resources/db/migration

Flyway:
-Crea automáticamente las tablas
-Registra el historial en flyway_schema_history
-Se ejecuta al iniciar la aplicación

///////////////////////////////
ENTIDAD PRINCIPAL: Task

Campos:
-id (BIGSERIAL)
-title (requerido)
-description (opcional)
-status (PENDING / IN_PROGRESS / DONE)
-created_at

Índices definidos:
- status: optimiza filtros por estado (pendiente, en progreso, completada)
- created_at: mejora ordenamientos y paginación por fecha de creación

//////////////////////////////
ENDPOINTS

LOGIN

POST http://localhost:8080/auth/login

Body:
{
  "username": "admin",
  "password": "admin123"
}

Respuesta:
{
  "token": "eyJhbGciOiJIUzI1NiJ9..."
}


CREAR TAREA

POST http://localhost:8080/tasks
Authorization: Bearer <TOKEN> 

Body:

{
  "title": "Configuracion",
  "description": "Nombre, parametros, opciones",
  "status": "PENDING"
}


LISTAR TAREAS (PAGINADO)

GET http://localhost:8080/tasks?page=0&size=5
Authorization: Bearer <TOKEN> 


OBTENER TAREA POR ID

GET http://localhost:8080/tasks/{id}
Authorization: Bearer <TOKEN> 

ACTUALIZAR TAREA

PUT http://localhost:8080/tasks/{id}
Authorization: Bearer <TOKEN> 

Body:
{
  "title": "Actualizar tarea",
  "description": "Nueva descripción",
  "status": "IN_PROGRESS"
}


ELIMINAR TAREA

DELETE http://localhost:8080/tasks/{id}
Authorization: Bearer <TOKEN> 

////////////////////////////////////////////
MANEJO DE RRORES

La API retorna errores en formato JSON uniforme:

- 400 Bad Request → errores de validación
- 401 Unauthorized → credenciales inválidas o token ausente
- 403 Forbidden → acceso denegado (token válido sin permisos)
- 404 Not Found → recurso inexistente
- 422 Unprocessable Entity → errores de negocio o sistema