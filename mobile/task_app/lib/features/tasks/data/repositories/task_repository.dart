import '../models/paginated_tasks_model.dart';
import '../models/task_model.dart';
import '../services/task_api_service.dart';

class TaskRepository {
  final TaskApiService _service;

  TaskRepository(this._service);

  Future<PaginatedTasksModel> getTasks({int page = 1}) async {
    final res = await _service.index(page: page);
    return PaginatedTasksModel.fromJson(res.data!['data'] as Map<String, dynamic>);
  }

  Future<TaskModel> createTask(Map<String, dynamic> data) async {
    final res = await _service.store(data);
    return TaskModel.fromJson(
      (res.data!['data'] as Map<String, dynamic>)['task'] as Map<String, dynamic>,
    );
  }

  Future<TaskModel> updateTask(int id, Map<String, dynamic> data) async {
    final res = await _service.update(id, data);
    return TaskModel.fromJson(
      (res.data!['data'] as Map<String, dynamic>)['task'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteTask(int id) => _service.destroy(id);
}
