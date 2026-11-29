# Guía de sustentación · Fila Cero

Guía para presentar el proyecto, hacer la demo y responder preguntas o cambios en vivo.

## 1. Guion de la exposición (10–12 min)

| Min | Diapositiva | Qué decir |
|---|---|---|
| 0:00 | Portada | Fila Cero: gestión de turnos para las sucursales del Banco del Galeras (banco ficticio). Java 17 + Spring Boot 3 + MongoDB, frontend React. |
| 0:40 | El problema y la solución | El cliente hace fila sin saber cuánto falta; la prioridad legal depende de que alguien la note. Fila Cero muestra filas en vivo, asigna turnos con puntaje justo y avisa al cliente. |
| 1:40 | Historias de usuario | 20 HU en 6 épicas (61 puntos), formato Como/Quiero/Para, criterios Gherkin, INVEST y mockup. Cada HU es un issue en GitHub. |
| 2:40 | Requisitos y RN | 22 RF, 14 RNF y 12 reglas de negocio, con matriz de trazabilidad HU → RF → componente → clase. |
| 3:30 | Vista de contexto | Un solo círculo (el sistema), rectángulos para actores y sistema externo. ENTRA = acciones; SALE = datos. MongoDB no aparece porque está dentro del sistema. |
| 4:20 | Vista funcional | Subsistema con 12 componentes, puertos, interfaces provistas (lollipop) y requeridas (socket); «delegate» desde los puertos de frontera. |
| 5:20 | Vista lógica | Herencia Usuario → Cliente/Asesor/Administrador, interfaz PoliticaPrioridad con 3 estrategias (polimorfismo), enumeraciones, multiplicidades y GRASP. |
| 6:20 | Vista de desarrollo | Capas Presentacion_Controller → Negocio_Service → Datos_Repository, más Modelo_de_Dominio. El controlador nunca toca repositorios. |
| 7:00 | Vista de despliegue | Tres capas: navegadores + Vercel, API en Docker sobre Render, MongoDB Atlas (arquitectura objetivo; la demo corre en un solo servicio de Render). |
| 7:40 | Secuencias y estados | HU_008 con `alt` (422 cerrado, 409 turno activo, 201 creado) y HU_013; ciclo de vida del turno (State). |
| 8:40 | Patrones | Strategy, Simple Factory, State, Observer, Chain of Responsibility, Repository, DTO e inyección de dependencias. |
| 9:20 | Demo | Ver la sección 2. |

## 2. Demo (3 min)

1. Inicio: sucursales con filas y tiempo estimado.
2. `cliente@filacero.co / Cliente123*` toma un turno de Caja → código `C-0xx`, posición y tiempo.
3. `rosa@filacero.co` (adulto mayor) toma turno → queda por delante (Preferencial +15 min).
4. `asesor1@filacero.co / Asesor123*` abre la Caja 1 y llama al siguiente; la pantalla de llamado lo muestra.
5. El cliente ve el aviso "te están llamando".
6. `admin@filacero.co / Admin123*` abre el tablero de indicadores.
7. Swagger (`/swagger-ui.html`): login y `POST /api/turnos`.

La demo se hace en https://fila-cero-banco-galeras.onrender.com. Abrir la página 1–2 minutos antes de exponer para que el servicio despierte. Plan B sin internet: `docker compose up --build` y `http://localhost:5173`.

## 3. Cambios en vivo más probables

| Cambio pedido | Dónde | Cómo |
|---|---|---|
| Cambiar la bonificación preferencial | `model/prioridad/PrioridadPreferencial.java` | `BONIFICACION = 15` → nuevo valor. La prueba `PrioridadTest` muestra el efecto. |
| Cambiar cuántos llamados antes de AUSENTE | `model/Turno.java` | `MAX_LLAMADOS = 3`. |
| Nuevo tipo de prioridad (p. ej. VIP) | `TipoPrioridad` + nueva clase | Añadir `VIP` al enum, crear `PrioridadVip implements PoliticaPrioridad` y registrarla en `FabricaPrioridades`. Ninguna otra clase cambia (Variaciones protegidas). |
| Nuevo trámite | `config/DatosIniciales.java` o `POST /api/tramites` | Prefijo de una letra y tiempo promedio. |
| Cambiar el horario de una sucursal | `PUT /api/sucursales/{id}` o `DatosIniciales` | `horaApertura` / `horaCierre`. |
| Nuevo estado del turno | `EstadoTurno` | Añadir el valor y sus transiciones en `siguientes()`; actualizar el diagrama de estados. |
| Cambiar el aviso "faltan 2" | `service/OyenteTurnos.java` | `AVISAR_CUANDO_FALTEN`. |

Después de cada cambio: `mvn test` (o dejar que GitHub Actions corra el CI al hacer push).

## 4. Preguntas frecuentes

- **¿Por qué MongoDB?** Los turnos son documentos independientes con historial; el contador diario usa `findAndModify` con `$inc`, que es atómico.
- **¿Cómo evitan dos asesores con el mismo turno?** Bloqueo optimista (`@Version` en `Turno`) y reintento en `AtencionServicio`.
- **¿Cómo se calcula el tiempo estimado?** RN4: ⌈personas antes × minutos promedio del trámite ÷ módulos abiertos⌉.
- **¿Por qué Strategy y no un `if`?** Cada prioridad es una clase; agregar una no modifica la cola (abierto/cerrado).
- **¿Dónde está la seguridad?** JWT firmado, BCrypt para contraseñas, roles en `SecurityConfig`, `FiltroJwt` en la cadena de filtros. Las credenciales solo existen como variables de entorno.
- **¿Qué pasa si el cliente no llega?** Tres llamados y pasa a AUSENTE (RN5).
- **¿Cómo se probó?** 32 pruebas JUnit + Mockito y 71 peticiones Postman/Newman en GitHub Actions en cada push.
- **¿Diferencia entre Cliente y Visitante?** El visitante no tiene cuenta: consulta filas y toma turno en el kiosco con su cédula.

## 5. Archivos clave

- Diagramas: `diagramas/*.png` y el proyecto `diagramas/vpp/FilaCero.vpp` (abrir con Visual Paradigm).
- Presentación: `docs/FilaCero-Exposicion.pptx`.
- Historias: `docs/historias/`, requisitos: `docs/02-requisitos.md`.
