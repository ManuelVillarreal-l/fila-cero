# 07 · Pruebas y despliegue

## Pruebas
- **Unitarias (JUnit 5 + Mockito):** reglas de prioridad, cola y tiempo estimado, ciclo de vida del turno, citas, módulo, tablero y servicios de turnos y atención.
- **API (Postman):** 71 peticiones por historia de usuario con aserciones (`postman/`).
- **CI (GitHub Actions):** compila, corre las pruebas, levanta la API con MongoDB real y ejecuta Postman con Newman en cada push.

## Despliegue
Aplicación publicada en **https://fila-cero-banco-galeras.onrender.com** (un solo servicio web de Render: app React + API Spring Boot + MongoDB en el mismo contenedor).

| Parte | Enlace |
|---|---|
| Aplicación | https://fila-cero-banco-galeras.onrender.com |
| API | https://fila-cero-banco-galeras.onrender.com/api/estado |
| Swagger | https://fila-cero-banco-galeras.onrender.com/swagger-ui.html |

La primera visita después de un rato sin uso tarda ~1 minuto mientras el servicio despierta.

![](https://github.com/ManuelVillarreal-l/fila-cero/raw/main/diagramas/vista-despliegue.png)

## Cómo probar la API
1. Abrir [Swagger](https://fila-cero-banco-galeras.onrender.com/swagger-ui.html) (o en local: `docker compose up --build` y `http://localhost:8080/swagger-ui.html`).
2. `POST /api/auth/login` con `admin@filacero.co` / `Admin123*`, copiar el token y pulsar **Authorize**.
3. O importar la colección de Postman con el entorno **Fila Cero - Local** y ejecutarla.
