import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/data/services/auth_api_service.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/tasks/data/repositories/task_repository.dart';
import 'features/tasks/data/services/task_api_service.dart';
import 'features/tasks/providers/task_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);

  final authService = AuthApiService(apiClient);
  final authRepo = AuthRepository(authService, tokenStorage);

  final taskService = TaskApiService(apiClient);
  final taskRepo = TaskRepository(taskService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepo, tokenStorage)),
        ChangeNotifierProvider(create: (_) => TaskProvider(taskRepo)),
      ],
      child: const App(),
    ),
  );
}
