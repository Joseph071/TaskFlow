import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksViewModel>();
    final task = model.findTask(taskId);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(task.description),
                const SizedBox(height: 16),
                Text('Prioridad: ${task.priority}'),
                Text(
                  task.isCompleted ? 'Estado: completada' : 'Estado: pendiente',
                ),
                Text('Usuario: ${task.userId}'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    context.read<TasksViewModel>().toggleCompleted(task.id);
                  },
                  child: Text(
                    task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como completada',
                  ),
                ),
                ElevatedButton(
                  onPressed: model.isSaving
                      ? null
                      : () async {
                          var title = task.title;
                          await showDialog<void>(
                            context: context,
                            builder: (dialogContext) {
                              final saving = dialogContext
                                  .watch<TasksViewModel>()
                                  .isSaving;
                              return AlertDialog(
                                title: const Text('Editar título'),
                                content: TextFormField(
                                  initialValue: task.title,
                                  decoration: const InputDecoration(
                                    labelText: 'Título',
                                  ),
                                  onChanged: (value) => title = value,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: saving
                                        ? null
                                        : () => Navigator.pop(dialogContext),
                                    child: const Text('Cancelar'),
                                  ),
                                  FilledButton(
                                    onPressed: saving
                                        ? null
                                        : () async {
                                            if (model.isSaving ||
                                                title.trim().length < 3) {
                                              return;
                                            }
                                            try {
                                              await model.updateTask(
                                                task.copyWith(
                                                  title: title.trim(),
                                                ),
                                              );
                                              if (dialogContext.mounted &&
                                                  ModalRoute.of(dialogContext)
                                                          ?.isCurrent ==
                                                      true) {
                                                Navigator.pop(dialogContext);
                                              }
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'Tarea actualizada',
                                                        ),
                                                      ),
                                                    );
                                              }
                                            } catch (_) {
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'No se pudo actualizar',
                                                    ),
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                    child: const Text('Guardar'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                  child: const Text('Editar título'),
                ),
                TextButton(
                  onPressed: model.isSaving
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Eliminar tarea'),
                              content: Text('¿Eliminar ${task.title}?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );
                          if (!context.mounted || confirmed != true) return;
                          try {
                            await context.read<TasksViewModel>().deleteTask(
                              task.id,
                            );
                            if (context.mounted &&
                                ModalRoute.of(context)?.isCurrent == true) {
                              context.pop();
                            }
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('No se pudo eliminar la tarea'),
                                ),
                              );
                            }
                          }
                        },
                  child: const Text('Eliminar tarea'),
                ),
              ],
            ),
    );
  }
}
