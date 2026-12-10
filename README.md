# TaskFlow

TaskFlow es una aplicación Flutter para organizar tareas de un taller de reparación de computadoras. Está dirigida a técnicos y estudiantes que necesitan saber qué actividades siguen pendientes.

## Alcance del proyecto

Las tareas de recepción, diagnóstico, generación de comprobantes y sincronización pueden quedar dispersas. TaskFlow reúne estas actividades en una lista y permite consultar su detalle, crear tareas, editar su título y eliminarlas con confirmación.

### Historias de usuario y criterios de aceptación

| Historia de usuario | Criterio de aceptación |
| --- | --- |
| Como técnico, quiero listar mis tareas para saber qué debo hacer. | La lista muestra el título, la prioridad y el estado de cada tarea. |
| Como técnico, quiero abrir una tarea para leer su descripción. | Al tocar una tarjeta, se abre el detalle correspondiente con descripción, prioridad, estado y usuario. |
| Como técnico, quiero crear una tarea para registrar un pendiente. | Tras enviar un formulario válido y recibir una respuesta exitosa, la tarea aparece en la lista. |
| Como técnico, quiero editar el título de una tarea para corregirlo. | El título actualizado aparece en la lista y en el detalle. |
| Como técnico, quiero eliminar una tarea para limpiar la lista. | Después de confirmar y recibir una respuesta exitosa, la tarea desaparece de la lista. |

### Modelo de datos

| Campo de `Task` | Tipo | Descripción |
| --- | --- | --- |
| `id` | `int` | Identificador de la tarea. |
| `title` | `String` | Título de la tarea. |
| `description` | `String` | Descripción de la tarea. |
| `priority` | `String` | Prioridad seleccionada en el formulario. |
| `isCompleted` | `bool` | Indica si la tarea está completada. |
| `userId` | `int` | Identificador del usuario asociado. |

El formulario devuelve un `TaskDraft` con el título, la descripción, la prioridad y una fecha opcional (`dueDate`, de tipo `DateTime?`). La fecha se usa en el borrador del formulario.

### Pantallas

- **Lista.** Muestra el título, la prioridad y el estado de cada tarea. Se puede actualizar desde la barra superior o deslizando hacia abajo. Desde aquí se abre el formulario, el detalle o la configuración.
- **Detalle.** Muestra la información de la tarea seleccionada. Permite cambiar su estado en memoria, editar el título y eliminarla con confirmación. Si el identificador es inválido o inexistente, muestra un mensaje.
- **Nueva tarea.** Valida que el título tenga al menos tres caracteres después de quitar los espacios de los extremos. Permite escribir una descripción, elegir la prioridad y seleccionar una fecha opcional.
- **Configuración.** Permite guardar y recuperar el nombre mostrado en el dispositivo.

## Requisitos

- Git para clonar el repositorio.
- Flutter SDK disponible en la terminal.
- Android SDK y un emulador Android o un teléfono Android con depuración USB habilitada.
- Conexión a Internet para descargar dependencias y consultar la API de práctica.

## Instalación

Clona el repositorio, entra en la carpeta y descarga las dependencias.

```sh
git clone https://github.com/Joseph071/TaskFlow.git
cd TaskFlow
flutter pub get
```

Inicia el emulador o conecta el teléfono. Comprueba que Flutter detecta el dispositivo y ejecuta la app.

```sh
flutter devices
flutter run
```

Si Flutter muestra varios dispositivos, elige el emulador o teléfono Android. Al abrir TaskFlow con Internet, debe aparecer la lista de tareas de prueba. Toca una tarjeta para comprobar que se abre su detalle.

## Arquitectura

```text
Pantallas → TasksViewModel → TaskRepository
                                  ↑ implementa
                           RemoteTaskRepository → TaskApiService → JSONPlaceholder
```

Las pantallas muestran el estado de la interfaz y delegan las acciones en `TasksViewModel`. El ViewModel coordina las operaciones a través de `TaskRepository`. En la app, `RemoteTaskRepository` usa `TaskApiService` para consultar la API y actualizar los datos en memoria.

| Archivo o carpeta | Responsabilidad |
| --- | --- |
| `lib/main.dart` | Punto de entrada y configuración de las dependencias de la app. |
| `lib/app/taskflow_app.dart` | Configuración de la app y sus rutas. |
| `lib/features/tasks/domain/task.dart` | Modelo `Task` y conversión desde JSON. |
| `lib/features/tasks/presentation/` | Lista, detalle, formulario, controles de búsqueda y `TasksViewModel`. |
| `lib/features/tasks/data/task_repository.dart` | Contrato para consultar y modificar tareas. |
| `lib/features/tasks/data/remote_task_repository.dart` | Implementación del repositorio que usa la API y traduce errores de carga. |
| `lib/features/tasks/data/task_api_service.dart` | Solicitudes HTTP mediante Dio. |
| `lib/features/tasks/data/local_task_repository.dart` | Repositorio con cinco tareas de ejemplo para trabajar en memoria. |
| `lib/core/` | Configuración, preferencias de usuario, tema y excepción `TaskFailure`. |
| `test/` | Pruebas automatizadas y repositorio en memoria para pruebas. |

## API y limitaciones

TaskFlow usa JSONPlaceholder con la URL base `https://jsonplaceholder.typicode.com`.

| Método y ruta | Uso en TaskFlow | Cuerpo JSON |
| --- | --- | --- |
| `GET /todos?userId=2` | Carga las tareas del usuario de prueba. El detalle usa la tarea ya cargada. | — |
| `POST /todos` | Crea una tarea. | `title`, `completed`, `userId` |
| `PATCH /todos/{id}` | Actualiza una tarea existente. | `title`, `completed` |
| `DELETE /todos/{id}` | Elimina una tarea tras la confirmación. | — |

La API devuelve `id`, `title`, `completed` y `userId`. `Task.fromJson` convierte `completed` en `isCompleted`. Para los campos ausentes, usa `Sin descripción (API)` y `Sin prioridad (API)`.

**JSONPlaceholder simula las escrituras.** Tras una respuesta exitosa, TaskFlow refleja el cambio en memoria. Al actualizar la lista o reiniciar la app, una nueva consulta recupera los datos originales. La descripción y la prioridad se manejan en la app. La fecha opcional queda en el borrador del formulario. El control del detalle para marcar una tarea como completada o pendiente modifica su estado en memoria.

Para probar la edición y la eliminación, usa una tarea de las que se cargaron desde la API. Una tarea creada con `POST` recibe una respuesta simulada, pero ese ID puede no existir para operaciones posteriores.

### Contrato previsto para una API propia

| Método y ruta | Operación |
| --- | --- |
| `GET /tasks` | Listar tareas. |
| `GET /tasks/:id` | Consultar una tarea. |
| `POST /tasks` | Crear una tarea. |
| `PATCH /tasks/:id` | Actualizar una tarea. |
| `DELETE /tasks/:id` | Eliminar una tarea. |

## Flujos de uso

### Lista y recuperación de errores

- Mientras llega la respuesta, la lista muestra un indicador de carga. Si la consulta devuelve cero tareas, muestra el estado vacío.
- Al actualizar sin conexión, aparece un mensaje de red. Después de recuperar la conexión, pulsa **Reintentar** para volver a cargar la lista.
- Si la API responde con un error HTTP, el mensaje incluye el código recibido. Si se agota el tiempo de espera, aparece **El servidor tardó demasiado**.

### Crear, editar y eliminar

1. Abre **Nueva tarea** y pulsa **Guardar** con el título vacío para comprobar la validación. Luego escribe un título válido, elige una prioridad y guarda. Comprueba que la lista muestra la nueva tarea tras la respuesta.
2. Abre una tarea de la API, pulsa **Editar título** y guarda un título válido. Comprueba el resultado en el detalle y en la lista.
3. Pulsa **Eliminar** y selecciona **Cancelar** para comprobar que la tarea sigue visible. Abre de nuevo el diálogo y confirma. Tras una respuesta exitosa, la app vuelve a la lista.
4. Las acciones de escritura se bloquean mientras hay una operación en curso. Si falla, la app muestra un mensaje de error.

### Preferencia de nombre

En **Mis tareas**, abre **Configuración** desde el engranaje. Escribe tu nombre y pulsa **Guardar**. Cierra la app, ábrela de nuevo en el mismo dispositivo y comprueba que el nombre se recupera. TaskFlow guarda esta preferencia con `SharedPreferencesAsync` bajo la clave `user_name`. El valor inicial es **Estudiante**.

### Búsqueda y filtro

Escribe parte de un título para buscar sin distinguir mayúsculas y minúsculas. Activa **Solo pendientes** para combinar ambos criterios. Si ninguna tarea coincide, la lista muestra un mensaje de búsqueda sin resultados. Borra el texto y desactiva el filtro para recuperar la lista completa.

## Pruebas y comprobaciones

Desde la raíz del repositorio, ejecuta:

```sh
dart format lib test
flutter analyze
flutter test
git diff --check
```

Las pruebas de carga usan `FakeTaskRepository` para trabajar con datos en memoria y simular fallos sin consultar JSONPlaceholder.

| Archivo | Qué comprueba |
| --- | --- |
| `test/task_model_test.dart` | Conversión de `completed` y prioridad por defecto. |
| `test/tasks_view_model_test.dart` | Estado vacío y mensaje de error al fallar la carga. |
| `test/task_widgets_test.dart` | Validación del título vacío, estado vacío y error con botón **Reintentar**. |
| `test/widget_test.dart` | Inicio de TaskFlow. |

## Capturas

![Pantalla de lista](docs/capturas/lista.png)

![Pantalla de detalle](docs/capturas/detalle.png)

![Pantalla de formulario](docs/capturas/formulario.png)

![Pantalla de error](docs/capturas/error.png)
