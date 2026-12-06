import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/core/task_failure.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(this.items, {this.loadFailure});
  final List<Task> items;
  final TaskFailure? loadFailure;

  @override
  Future<List<Task>> getTasks() async {
    final failure = loadFailure;
    if (failure != null) throw failure;
    return List.of(items);
  }

  @override
  void save(Task task) {
    final index = items.indexWhere((item) => item.id == task.id);
    if (index >= 0) items[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final task = Task(
      id: items.length + 1,
      title: title,
      description: '',
      priority: 'Media',
      isCompleted: false,
      userId: 1,
    );
    items.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async => save(task);
  @override
  Future<void> deleteTask(int id) async => items.removeWhere((t) => t.id == id);
}
