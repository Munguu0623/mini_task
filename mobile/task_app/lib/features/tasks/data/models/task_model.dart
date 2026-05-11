enum TaskStatus { pending, inProgress, completed }

extension TaskStatusX on TaskStatus {
  static TaskStatus fromString(String s) => switch (s) {
        'in_progress' => TaskStatus.inProgress,
        'completed' => TaskStatus.completed,
        _ => TaskStatus.pending,
      };

  String toApiString() => switch (this) {
        TaskStatus.inProgress => 'in_progress',
        TaskStatus.completed => 'completed',
        TaskStatus.pending => 'pending',
      };

  String get label => switch (this) {
        TaskStatus.inProgress => 'Хийгдэж байна',
        TaskStatus.completed => 'Дууссан',
        TaskStatus.pending => 'Хүлээгдэж байна',
      };
}

class TaskModel {
  final int id;
  final String title;
  final String? description;
  final TaskStatus status;
  final String? dueDate;
  final String createdAt;
  final String updatedAt;

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as int,
        title: json['title'] as String,
        description: json['description'] as String?,
        status: TaskStatusX.fromString(json['status'] as String),
        dueDate: json['due_date'] as String?,
        createdAt: json['created_at'] as String,
        updatedAt: json['updated_at'] as String,
      );

  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    TaskStatus? status,
    String? dueDate,
    String? createdAt,
    String? updatedAt,
  }) =>
      TaskModel(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        status: status ?? this.status,
        dueDate: dueDate ?? this.dueDate,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
