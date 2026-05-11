import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/tasks/data/models/task_model.dart';
import 'features/tasks/presentation/pages/task_form_page.dart';
import 'features/tasks/presentation/pages/task_list_page.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();

    _router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/',
      refreshListenable: auth,
      redirect: (ctx, state) {
        final status = auth.status;
        if (status == AuthStatus.unknown) return null;

        final onAuth = status == AuthStatus.authenticated;
        final loc = state.matchedLocation;
        final goingToAuth = loc == '/login' || loc == '/register';

        if (onAuth && goingToAuth) return '/tasks';
        if (!onAuth && !goingToAuth) return '/login';
        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (_, s) => const SplashPage()),
        GoRoute(path: '/login', builder: (_, s) => const LoginPage()),
        GoRoute(path: '/register', builder: (_, s) => const RegisterPage()),
        GoRoute(path: '/tasks', builder: (_, s) => const TaskListPage()),
        GoRoute(
          path: '/tasks/new',
          builder: (_, s) => const TaskFormPage(),
        ),
        GoRoute(
          path: '/tasks/:id/edit',
          builder: (_, state) => TaskFormPage(
            task: state.extra as TaskModel?,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TaskApp',
      theme: AppTheme.theme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
