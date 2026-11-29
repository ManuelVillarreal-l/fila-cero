# 07 · Pruebas y despliegue

## Pruebas
- **Unitarias (JUnit 5 + Mockito):** reglas de prioridad, cola y tiempo estimado, ciclo de vida del turno, citas, módulo, tablero y servicios de turnos y atención.
- **API (Postman):** 71 peticiones por historia de usuario con aserciones (`postman/`).
- **CI (GitHub Actions):** compila, corre las pruebas, levanta la API con MongoDB real y ejecuta Postman con Newman en cada push.

## Despliegue
> **Estado:** despliegue en la nube **pendiente**. La aplicación se ejecuta localmente con `docker compose up --build`.

| Parte | Plataforma prevista | Configuración |
|---|---|---|
| Frontend | Vercel | Carpeta `frontend`, variable `VITE_API_URL` |
| Backend | Render (Docker) | `render.yaml` + `backend/Dockerfile` |
| Base de datos | MongoDB Atlas M0 | Cadena de conexión privada (variable `MONGODB_URI`) |

![](https://github.com/ManuelVillarreal-l/fila-cero/raw/main/diagramas/vista-despliegue.png)

## Cómo probar la API
1. Levantar el proyecto con `docker compose up --build` y abrir Swagger en `http://localhost:8080/swagger-ui.html`.
2. `POST /api/auth/login` con `admin@filacero.co` / `Admin123*`, copiar el token y pulsar **Authorize**.
3. O importar la colección de Postman con el entorno **Fila Cero - Local** y ejecutarla.
