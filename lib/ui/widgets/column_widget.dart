import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/domain/board_column.dart';
import '../../blocs/kanban/kanban_bloc.dart';
import '../../blocs/kanban/kanban_event.dart';
import 'task_card_widget.dart';

class ColumnWidget extends StatelessWidget {
  final BoardColumn column;

  const ColumnWidget({super.key, required this.column});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 300,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DragTarget<DragItem>(
        onWillAcceptWithDetails: (details) => true,
        onAcceptWithDetails: (details) {
          final data = details.data;
          context.read<KanbanBloc>().add(MoveTask(
                taskId: data.task.id,
                sourceColumnId: data.sourceColumnId,
                destinationColumnId: column.id,
                destinationIndex: null,
              ));
        },
        builder: (context, candidateData, rejectedData) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        column.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${column.tasks.length}',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 20),
                  itemCount: column.tasks.length,
                  itemBuilder: (context, index) {
                    final task = column.tasks[index];
                    return DragTarget<DragItem>(
                      onWillAcceptWithDetails: (details) => details.data.task.id != task.id,
                      onAcceptWithDetails: (details) {
                        final data = details.data;
                        context.read<KanbanBloc>().add(MoveTask(
                              taskId: data.task.id,
                              sourceColumnId: data.sourceColumnId,
                              destinationColumnId: column.id,
                              destinationIndex: index,
                            ));
                      },
                      builder: (context, candidateData, rejectedData) {
                        return Column(
                          children: [
                            if (candidateData.isNotEmpty)
                              const _DropIndicator(),
                            TaskCardWidget(
                              task: task,
                              columnId: column.id,
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

}

class _DropIndicator extends StatelessWidget {
  const _DropIndicator();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: primary.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
    );
  }
}
