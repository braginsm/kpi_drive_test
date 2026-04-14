import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/kanban/kanban_bloc.dart';
import '../blocs/kanban/kanban_state.dart';
import 'widgets/column_widget.dart';

class KanbanScreen extends StatelessWidget {
  const KanbanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KPI DRIVE Kanban'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: BlocConsumer<KanbanBloc, KanbanState>(
        listener: (context, state) {
          if (state is KanbanError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is KanbanInitial || state is KanbanLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is KanbanLoaded) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: state.columns.length,
                itemBuilder: (context, index) {
                  return ColumnWidget(column: state.columns[index]);
                },
              ),
            );
          } else if (state is KanbanError) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: state.previousColumns.length,
                itemBuilder: (context, index) {
                  return ColumnWidget(column: state.previousColumns[index]);
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
