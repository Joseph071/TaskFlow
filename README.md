# TaskFlow

TaskFlow es una aplicación Flutter para organizar tareas de un taller de reparación de computadoras. Está dirigida a técnicos y estudiantes que necesitan consultar qué actividades siguen pendientes.

## Alcance del proyecto

Las tareas de recepción, diagnóstico, generación de comprobantes y sincronización pueden quedar dispersas. TaskFlow reúne estas actividades en una lista, permite consultar su detalle y cambiar su estado durante el uso de la aplicación.

### Historias de usuario y criterios de aceptación

| Historia de usuario | Criterio de aceptación |
| --- | --- |
| Como técnico, quiero listar mis tareas para saber qué debo hacer. | La lista muestra el título, la prioridad y el estado de cada tarea. |
| Como técnico, quiero abrir una tarea para leer su descripción. | Al tocar una tarjeta, se abre el detalle de esa tarea con descripción, prioridad, estado y usuario. |
| Como técnico, quiero crear una tarea para registrar un pendiente. | El formulario guarda una tarea válida y esta aparece en la lista. |
| Como técnico, quiero editar una tarea para corregir sus datos. | Los cambios guardados aparecen en la lista y en el detalle. |
| Como técnico, quiero eliminar una tarea terminada para limpiar la lista. | Después de confirmar la eliminación, la tarea desaparece de la lista. |

### Modelo de datos

| Campo de `Task` | Tipo | Descripción |
| --- | --- | --- |
| `id` | `int` | Identificador único de la tarea. |
| `title` | `String` | Título de la tarea. |
| `description` | `String` | Descripción de la tarea. |
| `priority` | `String` | Prioridad. En las tareas del taller puede ser Alta, Media o Baja. |
| `isCompleted` | `bool` | Indica si la tarea está completada. |
| `userId` | `int` | Identificador del usuario asociado. |

El formulario usa `TaskDraft` para devolver el título, la descripción, la prioridad y una fecha opcional (`dueDate`, de tipo `DateTime?`).

### Pantallas

- **Lista.** Muestra el título, la prioridad y un icono con el estado de cada tarea. Permite actualizar desde la barra superior o deslizando hacia abajo. El botón **Nueva tarea** abre el formulario.
- **Detalle.** Muestra la información de la tarea seleccionada y permite marcarla como completada o pendiente, editar su título y eliminarla con confirmación.
- **Nueva tarea.** Valida que el título tenga al menos tres caracteres sin contar los espacios de los extremos. Permite escribir una descripción, elegir la prioridad y seleccionar una fecha opcional. Al pulsar **Guardar** con datos válidos, vuelve a la lista y muestra una confirmación. La creación se realiza mediante `POST` y la lista se actualiza cuando la API la confirma. La fecha opcional forma parte del borrador.

- **Configuración.** Se abre con el engranaje de la lista. Permite guardar y recuperar el nombre mostrado.

### Requisitos no funcionales

- La navegación debe usar textos comprensibles.
- Si el ID de una tarea es inválido o inexistente, la app debe mostrar un mensaje.

## API de tareas

TaskFlow usa Dio para consultar las tareas de prueba de JSONPlaceholder mediante `GET` por HTTPS.

```text
https://jsonplaceholder.typicode.com/todos?userId=2
```

El parámetro `userId=2` filtra las tareas del usuario 2. La API devuelve `id`, `title`, `completed` y `userId`. El método `Task.fromJson` convierte `completed` en `isCompleted` y usa los siguientes valores cuando faltan campos.

| Campo | Valor por defecto |
| --- | --- |
| `description` | `Sin descripción (API)` |
| `priority` | `Sin prioridad (API)` |

`TaskApiService` realiza la consulta y registra el código HTTP en la consola. `RemoteTaskRepository` entrega las tareas a `TasksViewModel`, que avisa a la interfaz cuando cambia el estado de la consulta.

Marcar una tarea como completada o pendiente cambia su estado en memoria. Al actualizar la lista, la app vuelve a consultar el servidor y recupera su estado. Las cinco tareas del taller se conservan en `LocalTaskRepository` como datos de prueba.

### Operaciones previstas para una API propia

| Método y ruta | Operación |
| --- | --- |
| `GET /tasks` | Listar tareas. |
| `GET /tasks/:id` | Consultar el detalle de una tarea. |
| `POST /tasks` | Crear una tarea. |
| `PATCH /tasks/:id` | Actualizar una tarea. |
| `DELETE /tasks/:id` | Eliminar una tarea. |

## Cómo ejecutar el proyecto

Desde la raíz de `taskflow`, con Flutter instalado y un dispositivo o emulador disponible, ejecuta estos comandos.

```sh
flutter pub get
flutter run
```

Con Internet y el filtro `userId=2`, una consulta exitosa muestra en la consola `GET /todos?userId=2 → HTTP 200`.

## Sesión 8 — Estados de la lista remota

| Estado | Cómo probarlo | Resultado esperado |
| --- | --- | --- |
| Carga | Pulsa el icono de actualizar. Si la respuesta es muy rápida, reduce la velocidad de red del emulador. | Aparece un indicador mientras se espera la respuesta. |
| Datos | Abre la app con Internet y `userId=2`, y toca una tarjeta. | Aparece la lista remota y se abre el detalle de la tarea seleccionada. |
| Vacío | Cambia temporalmente `userId` a `9999` en `task_api_service.dart` y reinicia la app. Restaura el valor `2` al terminar. | Aparece el mensaje de lista vacía y el botón **Actualizar**. |
| Error | Desconecta Internet en el emulador y pulsa el icono de actualizar. | Aparece el mensaje de error y el botón **Reintentar**. |
| Recuperación | Reconecta Internet y pulsa **Reintentar**. | La lista remota vuelve a aparecer sin reiniciar la app. |

## Sesión 9 — Formulario de nueva tarea

| Caso | Cómo probarlo | Resultado esperado |
| --- | --- | --- |
| Título vacío | Abre **Nueva tarea** y pulsa **Guardar** sin escribir un título. | El formulario sigue abierto y solicita un título. |
| Título demasiado corto | Escribe `PC` y pulsa **Guardar**. | El formulario indica que el título necesita al menos tres caracteres. |
| Tarea válida sin fecha | Escribe `Revisar laptop Dell`, elige una prioridad y pulsa **Guardar** con la fecha vacía. | La app vuelve a la lista y muestra `Tarea creada`. |
| Tarea válida con fecha | Escribe un título válido, pulsa **Elegir fecha**, selecciona un día y guarda. | El formulario muestra la fecha seleccionada antes de guardar. Tras una creación exitosa, vuelve a la lista. |
| Volver sin guardar | Abre el formulario y pulsa la flecha de regreso. | La app vuelve a la lista sin mostrar una confirmación nueva. |
| Detalle de una tarea existente | Toca una tarjeta de la lista. | Se abre el detalle de la tarea seleccionada. |
## Sesión 10 — Crear, editar y eliminar tareas

TaskFlow crea tareas con POST /todos, edita el título con PATCH /todos/{id} y pide confirmación antes de enviar DELETE /todos/{id}. La descripción y la prioridad se conservan localmente. JSONPlaceholder simula las escrituras. Al volver a consultar la API, la lista recupera los datos originales.

[Capturas antes y después de crear, editar y eliminar](docs/evidencias/sesion-10/)

## Sesión 11 — Manejo de errores y recuperación

Al actualizar sin conexión, la lista muestra «Revisa tu conexión a internet». Una ruta inexistente muestra el código HTTP recibido y una espera agotada muestra «El servidor tardó demasiado». El botón **Reintentar** vuelve a consultar las tareas. Las operaciones de escritura se bloquean mientras hay una en curso y los controles se habilitan al terminar, incluso si falla la solicitud.

[Sin conexión](docs/evidencias/sesion-11/sin-conexion.png) · [Respuesta HTTP 404](docs/evidencias/sesion-11/http-404.png) · [Lista recuperada](docs/evidencias/sesion-11/recuperacion.png)

## Sesión 12 — Pruebas automatizadas

Las pruebas de carga usan `FakeTaskRepository` para trabajar en memoria y simular errores sin consultar JSONPlaceholder.

| Archivo | Qué comprueba |
| --- | --- |
| `test/task_model_test.dart` | Convierte `completed` en `isCompleted` y comprueba la prioridad por defecto. |
| `test/tasks_view_model_test.dart` | Comprueba el estado vacío y que un fallo de carga muestre el mensaje esperado y termine la espera. |
| `test/task_widgets_test.dart` | Verifica el mensaje del título vacío, el estado vacío de la lista y el mensaje de error con el botón **Reintentar**. |
| `test/widget_test.dart` | Comprueba que TaskFlow inicia. |

Ejecuta `flutter test` desde la raíz del proyecto. La salida sin fallos sirve como evidencia de la sesión.

## Sesión 13 — Preferencia de nombre

En **Mis tareas**, abre **Configuración** desde el engranaje. TaskFlow guarda el nombre en el dispositivo o perfil del navegador con `SharedPreferencesAsync`, bajo la clave `user_name`. Si todavía no hay un nombre guardado, el campo muestra **Estudiante**. El nombre es una preferencia local y la API de práctica funciona sin autenticación.

1. Escribe tu nombre, pulsa **Guardar** y toma una captura al ver **Nombre guardado**.
2. Cierra completamente la app y ejecútala de nuevo en el mismo dispositivo. Si usas la versión web, conserva el mismo perfil del navegador, la misma dirección y el mismo puerto.
3. Abre **Configuración** de nuevo y toma una segunda captura con el nombre recuperado.
