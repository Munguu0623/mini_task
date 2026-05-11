import 'task_model.dart';

class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) => PaginationMeta(
        currentPage: json['current_page'] as int,
        lastPage: json['last_page'] as int,
        perPage: json['per_page'] as int,
        total: json['total'] as int,
      );
}

class PaginatedTasksModel {
  final List<TaskModel> tasks;
  final PaginationMeta pagination;

  const PaginatedTasksModel({required this.tasks, required this.pagination});

  factory PaginatedTasksModel.fromJson(Map<String, dynamic> data) {
    final taskList = (data['tasks'] as List)
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return PaginatedTasksModel(
      tasks: taskList,
      pagination: PaginationMeta.fromJson(
        data['pagination'] as Map<String, dynamic>,
      ),
    );
  }
}
