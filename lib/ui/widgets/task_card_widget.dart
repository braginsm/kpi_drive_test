import 'package:flutter/material.dart';
import '../../models/domain/task_item.dart';

class DragItem {
  final TaskItem task;
  final String sourceColumnId;

  DragItem({required this.task, required this.sourceColumnId});
}

class TaskCardWidget extends StatelessWidget {
  final TaskItem task;
  final String columnId;

  const TaskCardWidget({
    super.key,
    required this.task,
    required this.columnId,
  });

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<DragItem>(
      data: DragItem(task: task, sourceColumnId: columnId),
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(8),
        child: _TaskCard(task: task, isDragging: true),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _TaskCard(task: task),
      ),
      child: _TaskCard(task: task),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskItem task;
  final bool isDragging;

  const _TaskCard({
    required this.task,
    this.isDragging = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Card(
        elevation: isDragging ? 4 : 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.name,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              if (task.description != null && task.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  task.description!,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
