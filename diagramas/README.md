# Diagramas UML de Fila Cero

Todos los diagramas se modelaron en **Visual Paradigm** (proyecto `vpp/FilaCero.vpp`). Cada elemento se puede rastrear a una historia de usuario (HU), a un requisito (RF/RNF) o a una regla de negocio (RN) y coincide con el código del repositorio.

| Vista | Archivo | Tipo de diagrama | Qué muestra |
|---|---|---|---|
| Contexto (nivel 0) | `vista-contexto.png` | Diagrama de flujo de datos (Yourdon) | El sistema como un solo círculo; actores y sistema externo como rectángulos; acciones que entran y datos que salen |
| Funcional | `vista-funcional.png` | Diagrama de componentes | Subsistema «subsystem» con 12 componentes, puertos, interfaces provistas (lollipop) y requeridas (socket), «delegate» hacia la frontera y sistemas externos |
| Lógica | `vista-logica.png` | Diagrama de clases | Dominio completo: herencia, interfaz con 3 estrategias, enumeraciones, multiplicidades, agregación/composición, patrones GRASP y GoF marcados |
| Desarrollo | `vista-desarrollo.png` | Diagrama de clases por capas | `Presentacion_Controller` → `Negocio_Service` → `Datos_Repository` + `Modelo_de_Dominio` |
| Despliegue | `vista-despliegue.png` | Diagrama de despliegue | Nodos: dispositivos, Vercel, Render (contenedor Docker), MongoDB Atlas, GitHub y el servicio de notificaciones |
| Secuencia HU_008 | `secuencia-tomar-turno.png` | Diagrama de secuencia | Tomar turno virtual con `alt`: sucursal cerrada (422), turno activo (409), éxito (201) |
| Secuencia HU_013 | `secuencia-llamar-siguiente.png` | Diagrama de secuencia | Llamar al siguiente con la cola por prioridad (Strategy), cambio de estado (State) y evento (Observer) |
| Estados del turno | `estados-turno.png` | Máquina de estados | Ciclo de vida del `Turno` que implementa `EstadoTurno` |

## Vista de contexto (nivel 0)

| Flecha | Sentido | HU / RF |
|---|---|---|
| Visitante: consulta sucursales, toma turno en kiosco, se registra | Entra | HU_001, HU_007, HU_009 |
| Visitante: estado de las filas, tiquete, pantalla de llamados | Sale | HU_007, HU_009, HU_018 |
| Cliente: inicia sesión, toma o cancela turno, agenda cita, check-in, califica | Entra | HU_002, HU_008, HU_011, HU_016, HU_017, HU_019 |
| Cliente: turno con posición y tiempo, avisos, citas, historial | Sale | HU_010, RF_021, RF_022 |
| Asesor: abre módulo, llama, atiende, marca ausente, transfiere | Entra | HU_012 a HU_015 |
| Asesor: turno asignado y filas de su módulo | Sale | HU_012, HU_013 |
| Administrador: gestiona sucursales, trámites, módulos y asesores | Entra | HU_003 a HU_006 |
| Administrador: tablero de indicadores | Sale | HU_020 |
| Servicio de notificaciones: aviso del turno / confirmación | Sale / Entra | RF_021, RNF_012 |

MongoDB Atlas está **dentro** del sistema (es su base de datos), por eso no aparece en el contexto.

## Vista funcional: componente → código → HU/RF

| Componente | Clases | HU / RF |
|---|---|---|
| Seguridad y cuentas | `AuthController`, `AuthServicio`, `JwtServicio`, `FiltroJwt` | HU_001, HU_002 |
| Sucursales y trámites | `SucursalController`, `TramiteController`, servicios | HU_003, HU_004, HU_007 |
| Configuración de atención | `ModuloController`, `AsesorController`, servicios | HU_005, HU_006 |
| Turnos | `TurnoController`, `KioscoController`, `TurnoServicio` | HU_008 a HU_011, HU_019 |
| Cola y prioridades | `ColaServicio`, `ColaAtencion`, `PoliticaPrioridad`, `FabricaPrioridades` | RN3, RN4 |
| Atención en ventanilla | `AtencionController`, `AtencionServicio` | HU_012 a HU_015 |
| Citas | `CitaController`, `CitaServicio` | HU_016, HU_017 |
| Pantalla de llamado | `PantallaController`, `PantallaServicio` | HU_018 |
| Indicadores | `TableroController`, `TableroServicio`, `ReporteIndicadores` | HU_020 |
| Notificaciones | `OyenteTurnos`, `NotificacionServicio`, `NotificacionController` | RF_021 |
| Persistencia | Repositorios Spring Data, `ContadorTurnosRepository` | RNF_002, RNF_013 |
| Integración de notificaciones | `NotificadorTurnos`, `NotificadorSimulado` | RNF_012 |

Puertos de frontera: `IApiCliente`, `IApiKiosco`, `IApiPantalla`, `IApiAsesor`, `IApiAdministracion` (consumidos por los frontends), y puertos requeridos hacia el proveedor de mensajes y MongoDB Atlas.

## Patrones de diseño

| Patrón | Dónde | Diagrama |
|---|---|---|
| GRASP Controlador | Cada `*Controller` | Desarrollo |
| GRASP Experto | `Turno`, `Cliente`, `Sucursal`, `Tramite`, `Modulo`, `Cita`, `ColaAtencion` | Lógica («Experto») |
| GRASP Creador | `ReporteIndicadores` → `LineaIndicador`; `TurnoServicio` → `Turno` | Lógica, Secuencia HU_008 |
| GRASP Polimorfismo + GoF Strategy | `PoliticaPrioridad` y sus 3 estrategias | Lógica, Secuencia HU_013 |
| GRASP Fabricación pura + Simple Factory | `FabricaPrioridades`, `ColaServicio`, `ContadorTurnosRepository` | Lógica, Desarrollo |
| GoF State | `EstadoTurno` / `Turno` | Lógica, Estados |
| GoF Observer | `EventoTurno` → `OyenteTurnos` | Lógica, Secuencias |
| Indirección / Variaciones protegidas | `NotificadorTurnos` | Lógica, Funcional |
| Chain of Responsibility | `FiltroJwt` | Desarrollo |
| Repository, DTO, Inyección de dependencias | Toda la aplicación | Desarrollo |

## Cómo se construyeron

Los diagramas se crearon en Visual Paradigm a partir de las historias de usuario y del código fuente (`Project > Import > XML` para cargar el modelo y ajuste manual de la presentación). Las imágenes PNG se exportaron con `Project > Export > Active Diagram as Image`.
