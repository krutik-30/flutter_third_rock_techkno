import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_theme.dart';
import 'features/tasks/data/datasources/task_local_datasource.dart';
import 'features/tasks/data/repositories/task_repository.dart';
import 'features/tasks/presentation/bloc/task_bloc.dart';
import 'features/tasks/presentation/screens/task_list_screen.dart';
import 'services/gemini_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => GeminiService()),
        RepositoryProvider(
          create: (_) => TaskRepository(
            localDataSource: TaskLocalDataSource(),
          ),
        ),
      ],
      child: BlocProvider(
        create: (ctx) => TaskBloc(
          repository: ctx.read<TaskRepository>(),
          geminiService: ctx.read<GeminiService>(),
        )..add(LoadTasksEvent()),
        child: MaterialApp(
          title: 'Smart Task Manager',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          home: const TaskListScreen(),
        ),
      ),
    );
  }
}
