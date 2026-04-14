import 'package:equatable/equatable.dart';

abstract class KanbanEvent extends Equatable {
  const KanbanEvent();

  @override
  List<Object?> get props => [];
}

class LoadBoard extends KanbanEvent {}

class MoveTask extends KanbanEvent {
  final String taskId;
  final String sourceColumnId;
  final String destinationColumnId;
  final int? destinationIndex;

  const MoveTask({
    required this.taskId,
    required this.sourceColumnId,
    required this.destinationColumnId,
    this.destinationIndex,
  });

  @override
  List<Object?> get props => [taskId, sourceColumnId, destinationColumnId, destinationIndex];
}
