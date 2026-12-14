import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'package:taskflow/features/tasks/domain/task.dart';

import 'fake_task_repository.dart';

import 'package:taskflow/core/task_failure.dart';

void main() {
  testWidgets('formulario pide un título', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>(
        create: (_) => TasksViewModel(FakeTaskRepository([])),
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(
      find.text('Escribe el nombre de la tarea del taller.'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('lista muestra el error y el botón Reintentar', (tester) async {
    const failure = TaskFailure('Revisa tu conexión a internet.');
    final model = TasksViewModel(FakeTaskRepository([], loadFailure: failure));
    addTearDown(model.dispose);
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text(failure.message), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('Reintentar recupera la lista después de un error', (
    tester,
  ) async {
    const failure = TaskFailure('Revisa tu conexión a internet.');
    final repository = FakeTaskRepository([
      const Task(
        id: 1,
        title: 'Revisar equipo',
        description: 'Diagnóstico',
        priority: 'Media',
        isCompleted: false,
        userId: 1,
      ),
    ], loadFailure: failure);
    final model = TasksViewModel(repository);
    addTearDown(model.dispose);
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(find.text(failure.message), findsOneWidget);
    expect(find.text('Revisar equipo'), findsNothing);

    repository.loadFailure = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Revisar equipo'), findsOneWidget);
    expect(find.text(failure.message), findsNothing);
    expect(find.text('Reintentar'), findsNothing);
  });
}
