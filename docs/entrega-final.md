# Presentación escrita de TaskFlow

## 1. Proyecto

- **Repositorio:** [TaskFlow en GitHub](https://github.com/Joseph071/TaskFlow)
- **APK:** [Descargar app-release.apk](https://github.com/Joseph071/TaskFlow/releases/download/v1.0.0/app-release.apk)
- **Problema que resuelve:** En un taller de reparación de computadoras, las tareas de recepción y diagnóstico pueden quedar dispersas. TaskFlow las reúne en una lista y permite consultar cuáles están pendientes.
- **Usuario objetivo:** Técnicos y estudiantes que organizan las tareas de un taller de reparación de computadoras.
- **Historial:** La rama `main` del repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación

![Listado de tareas](capturas/lista.png)

La pantalla principal muestra las tareas cargadas desde la API.

![Detalle de una tarea](capturas/detalle.png)

Al seleccionar una tarea, se abre su detalle con el título, la descripción, la prioridad y el estado.

![Formulario de nueva tarea](capturas/formulario.png)

Al pulsar Guardar con el título vacío, la aplicación solicita el nombre de la tarea

![Error de conexión con opción de reintentar](capturas/error.png)

Cuando falla la conexión, la app muestra un mensaje y ofrece el botón **Reintentar**.

## 3. Cómo funciona

- **Arquitectura:** View → ViewModel → Repository → TaskApiService → API.
- **API:** JSONPlaceholder, con URL base `https://jsonplaceholder.typicode.com`. TaskFlow usa `GET /todos?userId=2` para listar, `POST /todos` para crear, `PATCH /todos/{id}` para editar y `DELETE /todos/{id}` para eliminar.
- **Flujo comprobado en Android:** Abrí la lista y el detalle de una tarea. En el formulario, la app me pidió escribir un título al intentar guardar con el campo vacío. Luego edité el título de una tarea cargada desde la API y comprobé que el nuevo título apareció en el detalle y en la lista.
- **Pruebas:** `flutter analyze` terminó sin problemas y `flutter test` pasó las 8 pruebas.
- **Limitación:** JSONPlaceholder simula las escrituras. TaskFlow refleja los cambios durante el uso, pero al volver a consultar la API se recuperan los datos originales.