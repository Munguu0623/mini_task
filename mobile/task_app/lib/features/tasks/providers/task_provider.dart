import 'package:flutter/material.dart';
import '../../../core/network/api_exception.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repo;

  TaskProvider(this._repo);

  // --- State ---
  List<TaskModel> _tasks = [];
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoading = false;
  bool _isPaginating = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  TaskStatus? _activeFilter;

  // --- Getters ---
  bool get isLoading => _isLoading;
  bool get isPaginating => _isPaginating;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  TaskStatus? get activeFilter => _activeFilter;
  bool get hasMore => _currentPage < _lastPage;

  List<TaskModel> get filteredTasks => _activeFilter == null
      ? _tasks
      : _tasks.where((t) => t.status == _activeFilter).toList();

  // --- Load ---
  Future<void> loadTasks({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _tasks = [];
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repo.getTasks(page: _currentPage);
      _tasks = [..._tasks, ...result.tasks];
      _lastPage = result.pagination.lastPage;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadNextPage() async {
    if (_isPaginating || !hasMore) return;
    _currentPage++;
    _isPaginating = true;
    notifyListeners();

    try {
      final result = await _repo.getTasks(page: _currentPage);
      _tasks = [..._tasks, ...result.tasks];
      _lastPage = result.pagination.lastPage;
    } on ApiException catch (_) {
      _currentPage--;
    } finally {
      _isPaginating = false;
      notifyListeners();
    }
  }

  // --- CRUD ---
  Future<TaskModel?> createTask(Map<String, dynamic> data) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final task = await _repo.createTask(data);
      _tasks.insert(0, task);
      notifyListeners();
      return task;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<TaskModel?> updateTask(int id, Map<String, dynamic> data) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _repo.updateTask(id, data);
      final idx = _tasks.indexWhere((t) => t.id == id);
      if (idx != -1) _tasks[idx] = updated;
      notifyListeners();
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTask(int id) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repo.deleteTask(id);
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void setFilter(TaskStatus? status) {
    _activeFilter = status;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
