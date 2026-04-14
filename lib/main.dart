import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/kanban/kanban_bloc.dart';
import 'blocs/kanban/kanban_event.dart';
import 'repositories/api_client.dart';
import 'repositories/kanban_repository.dart';
import 'ui/kanban_screen.dart';

void main() {

  final apiClient = ApiClient();
  final kanbanRepository = KanbanRepository(apiClient: apiClient);

  runApp(KanbanApp(kanbanRepository: kanbanRepository));
}

class KanbanApp extends StatelessWidget {
  final KanbanRepository kanbanRepository;

  const KanbanApp({super.key, required this.kanbanRepository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: kanbanRepository,
      child: BlocProvider(
        create: (context) => KanbanBloc(repository: kanbanRepository)..add(LoadBoard()),
        child: MaterialApp(
          title: 'KPI DRIVE Kanban',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F4C81),
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.interTextTheme(
              Theme.of(context).textTheme,
            ),
          ),
          home: const KanbanScreen(),
        ),
      ),
    );
  }
}
