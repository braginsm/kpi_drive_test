import 'package:equatable/equatable.dart';
import '../../models/domain/board_column.dart';

abstract class KanbanState extends Equatable {
  const KanbanState();

  @override
  List<Object?> get props => [];
}

class KanbanInitial extends KanbanState {}

class KanbanLoading extends KanbanState {}

class KanbanLoaded extends KanbanState {
  final List<BoardColumn> columns;

  const KanbanLoaded({required this.columns});

  @override
  List<Object?> get props => [columns];
}

class KanbanError extends KanbanState {
  final String message;
  final List<BoardColumn> previousColumns;

  const KanbanError({
    required this.message,
    required this.previousColumns,
  });

  @override
  List<Object?> get props => [message, previousColumns];
}
