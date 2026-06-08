# Memoria Técnica del Proyecto Final de Ciclo (PFC) - DAW
## Título del Proyecto: **FullScores**
**Autor:** [Tu Nombre]  
**Curso:** Curso 2026/2027  
**Ciclo Formativo:** Técnico Superior en Desarrollo de Aplicaciones Web (DAW)

---

## 1. Codificación

### a. Tecnologías Elegidas y su Justificación

Para el desarrollo del proyecto **FullScores**, se ha adoptado una arquitectura moderna de desacoplamiento total mediante una API REST en el backend y un cliente nativo/multiplataforma en el frontend. A continuación, se detalla la justificación y comparación del stack tecnológico:

#### Comparativa del Backend

| Tecnología | Pros | Contras | Justificación para FullScores |
| :--- | :--- | :--- | :--- |
| **Python + FastAPI** | Rendimiento asíncrono extremo, documentación automática interactiva (OpenAPI/Swagger), validación estricta de tipos nativos con Pydantic. | Comunidad más pequeña que Node.js pero en crecimiento exponencial. | **ELEGIDO**. Su velocidad de desarrollo, generación automática de documentación de endpoints y bajo consumo de memoria lo hacen ideal para una API REST ágil. |
| **Node.js + Express** | Gran ecosistema de librerías, JavaScript único en todo el stack. | Monohilo por defecto, requiere configurar TypeScript y librerías externas de validación manualmente. | Descartado en favor de la robustez de tipos nativa que ofrece Pydantic y la facilidad de documentación de FastAPI. |
| **PHP + Laravel** | Ecosistema muy maduro, despliegue sencillo. | Más lento en la ejecución de APIs asíncronas, consumo elevado de recursos. | Descartado por requerir un rendimiento en tiempo real óptimo para consultas de partidos. |

#### Comparativa del Frontend (Cliente)

| Tecnología | Pros | Contras | Justificación para FullScores |
| :--- | :--- | :--- | :--- |
| **Flutter + Dart** | Compilación a código de máquina nativo (rendimiento óptimo), interfaz consistente e idéntica en Android e iOS, recarga rápida en caliente (*Hot Reload*). | Curva de aprendizaje inicial con el lenguaje Dart. | **ELEGIDO**. Garantiza una experiencia de usuario sumamente fluida (60 FPS), animaciones premium nativas y un único código fuente para múltiples plataformas. |
| **React Native** | Reutiliza conocimientos de React. | Puente (*Bridge*) de comunicación de JavaScript que puede lastrar el rendimiento de renderizado en listas largas de partidos o clasificaciones. | Descartado para asegurar el máximo rendimiento visual y evitar desfases en layouts complejos. |

#### Comparativa del Motor de Base de Datos

| Tecnología | Pros | Contras | Justificación para FullScores |
| :--- | :--- | :--- | :--- |
| **MySQL / MariaDB** | Relacional, extremadamente robusto, transacciones ACID nativas, alta compatibilidad en hostings. | Escalabilidad horizontal más compleja que NoSQL (MongoDB). | **ELEGIDO**. El modelo de datos de FullScores (Ligas, Equipos, Partidos y Usuarios) es altamente relacional. Las restricciones de integridad referencial aseguran que no haya partidos huérfanos. |
| **MongoDB** | Flexibilidad de esquemas. | No garantiza integridad referencial estricta por defecto, peligro de inconsistencia en tablas de clasificaciones. | Descartado debido a la necesidad de asegurar cálculos matemáticos exactos en las clasificaciones. |

---

### b. Entorno Servidor

#### i. Descripción General
El backend está estructurado como una **API RESTful asíncrona** desarrollada sobre **FastAPI** y servida mediante **Uvicorn** (un servidor web ASGI de alto rendimiento basado en uvloop y httptools).
La API expone múltiples routers especializados para modularizar el sistema:
* `/auth`: Registro de usuarios, login, y borrado de cuentas.
* `/ligas`: Creación, edición de nombre/logo, y asignación de roles de administrador.
* `/equipos`: CRUD completo de equipos y subida asíncrona de logos en Base64.
* `/partidos`: Creación de enfrentamientos, generación automática de calendarios (todos contra todos) y registro de marcadores.
* `/clasificacion`: Consulta de las estadísticas físicas en tiempo real de los equipos.

#### ii. Seguridad: Evitar Inyección SQL y Robustez de Datos
La seguridad en la base de datos es una prioridad absoluta en el backend de FullScores:
1. **Consultas Parametrizadas**: No se concatena jamás texto plano para componer consultas SQL. Se utilizan marcadores de posición (`%s` o `:param`) provistos por los conectores SQL nativos o SQLAlchemy. El motor de base de datos trata los valores de los parámetros estrictamente como datos, neutralizando cualquier intento de inyección de código malicioso.
2. **Validación con Pydantic**: FastAPI valida automáticamente los datos entrantes (*payloads*) contra esquemas fuertemente tipados. Si un usuario intenta enviar texto donde se espera un `int` (como el ID de un equipo), el servidor rechaza la petición con un error HTTP 422 antes de que llegue a tocar la capa de la base de datos.
3. **Cifrado de Contraste**: Las contraseñas de los usuarios nunca se guardan en texto plano en MySQL. Se utiliza el algoritmo de hash **bcrypt** (a través de la librería `passlib`), generando un hash criptográfico de un solo sentido para el registro y la verificación.

#### iii. Evitar o Capturar Errores y Warnings
Para garantizar que el servidor nunca se detenga ante una petición inesperada:
* Se implementan bloques `try-except` jerárquicos en cada controlador de la API.
* Los errores controlados devuelven excepciones HTTP semánticas mediante `HTTPException` (por ejemplo, código `404 Not Found` si una liga no existe, o `401 Unauthorized` si el token expira).
* Se capturan los errores inesperados de base de datos a nivel global y se registran en los logs del servidor, devolviendo una respuesta limpia `500 Internal Server Error` al cliente en lugar de exponer trazas internas de la base de datos, lo cual supondría una brecha de seguridad.

---

### c. Entorno Cliente

#### i. Descripción General
El cliente es una aplicación móvil nativa desarrollada con **Flutter** estructurada bajo el patrón de arquitectura **MVVM (Model-View-ViewModel)** mediante el uso del framework de gestión de estado **Provider**:
* **Modelos**: Representan las entidades puras de datos (`Liga`, `Equipo`, `Partido`, `Usuario`, `ClasificacionEntry`).
* **Providers (State Management)**: Controlan la lógica de negocio, consumen la API REST mediante peticiones HTTP asíncronas y notifican de forma reactiva a las pantallas los cambios del estado global (ej. `ThemeProvider`, `AuthProvider`, `LigaProvider`, `LigaDetalleProvider`).
* **Vistas (Screens/Widgets)**: UI declarativa y adaptativa diseñada bajo directrices premium de diseño moderno (tema oscuro inteligente, bordes redondeados tipo tarjetas, y micro-animaciones en los botones).

#### ii. Asegurar la Funcionalidad en múltiples plataformas y tamaños
* **Adaptación Responsiva**: En lugar de definir tamaños fijos estáticos, se emplean componentes flexibles como `Expanded`, `Flexible`, `ListView.builder` y la consulta del `MediaQuery` del dispositivo para asegurar que la app se adapte perfectamente tanto a pantallas de teléfonos pequeños de 5 pulgadas como a tablets.
* **Compatibilidad Multiplataforma**: Al compilar directamente a código nativo de ARM para Android e iOS, se elimina cualquier problema de compatibilidad. Flutter renderiza directamente sus propios widgets mediante el motor gráfico de alto rendimiento **Impeller** o **Skia**, garantizando que el diseño y el funcionamiento sean exactamente idénticos en cualquier teléfono moderno del mercado.
* **Soporte Offline Temporal y Seguridad de Tráfico**: Configuración del archivo `AndroidManifest.xml` con permisos explícitos de Internet y habilitación explícita del parámetro `usesCleartextTraffic="true"` para asegurar la comunicación local fluida sobre conexiones HTTP de desarrollo en redes domésticas.

---

## 2. Documentación Interna de Código

En tu memoria académica debes anexar la documentación técnica del código. A continuación se presentan las plantillas de documentación utilizadas en el proyecto para que los revisores validen el estándar de calidad:

### i. Descripción de Cabecera de Ficheros (Ejemplo en Dart y Python)

Cada fichero del proyecto incluye un encabezado descriptivo estandarizado:

**Ejemplo para el Backend (Python):**
```python
"""
Fichero: backend/routers/partidos.py
Autor: [Tu Nombre]
Fecha de Creación: 15/05/2026
Función: Exponer los servicios de creación de partidos, registro de resultados
         y generación automatizada de calendarios mediante algoritmo round-robin.
"""
```

**Ejemplo para el Frontend (Dart):**
```dart
/// Fichero: fullscores/lib/screens/ligas/detalle_liga_screen.dart
/// Autor: [Tu Nombre]
/// Fecha de Creación: 12/05/2026
/// Función: Interfaz detallada de una liga. Gestiona pestañas dinámicas de partidos,
///          clasificación por jornada y gestión de administración de roles.
```

### ii. Descripción de Funciones (Ejemplos)

**Función de Backend (Python):**
```python
def generar_calendario_liga(id_liga: int, db: Session):
    """
    Autor: [Tu Nombre]
    Fecha: 16/05/2026
    Función: Genera de forma automática todos los enfrentamientos posibles de ida y vuelta
             entre los equipos inscritos en una liga concreta usando el algoritmo Round-Robin.
    Parámetros:
        - id_liga (int): Identificador único de la liga.
        - db (Session): Sesión activa de conexión a base de datos.
    Retorno:
        - bool: True si se generaron con éxito, False en caso contrario.
    """
```

**Función de Frontend (Dart):**
```dart
List<ClasificacionEntry> _calcularClasificacionJornada({
  required List<Equipo> equipos,
  required List<Partido> partidos,
  required int maxJornada,
}) {
  /// Autor: [Tu Nombre]
  /// Fecha: 19/05/2026
  /// Función: Calcula en el lado del cliente y en tiempo real el estado acumulado
  ///          de la clasificación de los equipos hasta una jornada específica seleccionada.
  /// Parámetros:
  ///   - equipos: Lista total de equipos inscritos.
  ///   - partidos: Lista total de partidos programados y sus resultados.
  ///   - maxJornada: Número máximo de jornada a computar.
  /// Retorna: Lista ordenada de la clasificación con posiciones recalculadas.
}
```

---

## 3. Despliegue

### a. Diagrama de Despliegue de la Aplicación

A continuación, se detalla el esquema físico de despliegue de **FullScores** en un entorno de red local durante las fases de pruebas y desarrollo:

```mermaid
graph TD
    subgraph Red_Local_Wi-Fi_Ethernet [Red Local Doméstica - Router]
        subgraph Dispositivo_Movil_Cliente [Dispositivo Móvil Físico - Android / iOS]
            App_Flutter[Cliente Flutter / Dart]
        end

        subgraph PC_Servidor_Local [Ordenador Anfitrión - PC con Windows]
            direction TB
            FastAPI_Server[Servidor ASGI - Uvicorn / FastAPI]
            MySQL_DB[(Base de Datos - MySQL Server)]
            Uploads_Dir[Carpeta Estática /uploads - Logos]
        end
        
        App_Flutter -- Peticiones HTTP REST sobre Puerto 8000 --> FastAPI_Server
        FastAPI_Server -- Conexión SQL sobre Puerto 3306 --> MySQL_DB
        FastAPI_Server -- Almacenamiento local de Logos --> Uploads_Dir
    end
```

### b. Descripción del Despliegue e Instalación

#### 1. Fichero de Configuración
A diferencia de los entornos web tradicionales (que usan archivos `.cfg` o `web.xml`), en el desarrollo multiplataforma móvil con Flutter se ha centralizado la configuración en el archivo estático de configuración de API:
* **Fichero:** [api_config.dart](file:///c:/Users/crilu/Desktop/proyecto%20final%20-%20fullscores/fullscores/lib/config/api_config.dart)
* **Contenido:**
  ```dart
  class ApiConfig {
    static const String baseUrl = 'http://192.168.1.137:8000';
  }
  ```
  Este fichero permite alternar instantáneamente la dirección del servidor sin necesidad de modificar el código fuente de los Providers.

#### 2. Servidor Hosting Utilizado
* **Fase de Desarrollo y Pruebas**: Se ha utilizado un servidor propio **Host local de red** configurando el servidor ASGI Uvicorn para escuchar en la dirección `0.0.0.0` en el puerto `8000`. Esto permite la interconexión transparente en tiempo real de dispositivos físicos de telefonía móvil conectados a la misma red local Wi-Fi.
* **Propuesta de Hosting de Producción**: Para la puesta en marcha global de la aplicación se propone el despliegue del Backend en **Render** (entorno PaaS gratuito) o **DigitalOcean** (VPS Linux basado en contenedores Docker), y la base de datos en una base de datos gestionada de **Aiven MySQL** de nivel gratuito.

---

## 4. Herramientas de Apoyo y Gestión de Pruebas

### a. Herramientas de Apoyo
* **Control de Versiones**: **Git** y **GitHub** para la gestión de ramas, control de cambios en el código y copias de seguridad remotas.
* **Entornos de Desarrollo (IDE)**: **Visual Studio Code** y **Android Studio** con extensiones de Flutter y Python.
* **Analizadores de Código y Linters**:
  * En el Backend: **Flake8** y **Pylint** para asegurar un código Python limpio y adaptado al estándar PEP 8.
  * En el Frontend: **Flutter Linter** (`flutter_lints`) para garantizar el cumplimiento de las guías oficiales de estilo de Dart.
* **Gestión y Depuración de APIs**: **Swagger UI** (incorporado de forma nativa en FastAPI en la ruta `/docs`), permitiendo realizar pruebas funcionales de todos los endpoints directamente desde un navegador web.

### b. Gestión de Pruebas

Para garantizar el correcto funcionamiento del software y una robustez digna de un entorno de producción, se ha realizado una suite exhaustiva de pruebas clasificadas por categorías:

#### 1. Pruebas Unitarias (Backend)
Se ha verificado el funcionamiento lógico e individual de funciones críticas de backend sin conectividad externa:
* **Algoritmo de clasificación**: Pruebas con datos sintéticos de partidos (victorias, derrotas, empates) y comprobación de que el resultado de puntos y la diferencia de goles calculada sea matemáticamente exacto.
* **Encriptación de Contraseñas**: Validación de que un hash de contraseña no pueda revertirse a texto plano y que coincida al autenticar.

#### 2. Pruebas de Integración (Conectividad)
* **Subida de Logos en Base64**: Envío de imágenes codificadas desde el móvil, guardado correcto del archivo físico en el directorio `/uploads` del servidor y almacenamiento correcto del path relativo en la base de datos MySQL.
* **Registro de Resultados**: Validación de que al modificar un marcador de partido, la tabla física de clasificaciones en la base de datos se recalcula instantáneamente y refleja el nuevo estado al volver a cargar el panel del cliente.

#### 3. Pruebas de Usuario / UX
* **Prueba de Modo Oscuro Reactivo**: Comprobación visual de que al alternar el interruptor en la pestaña de Ajustes de Perfil, todas las pantallas en la pila del navegador móvil adaptan de forma inmediata sus textos a color blanco y sus fondos a tonos grisáceos oscuros/negros de alto contraste, garantizando una legibilidad óptima.
* **Flujo de Roles (Admin vs Participante)**: Validación de que un usuario con rol de "Participante" tiene completamente bloqueados los botones de añadir partidos, crear equipos o editar clasificaciones, mientras que el "Administrador" cuenta con accesos directos e interactivos inmediatos para estas gestiones.
