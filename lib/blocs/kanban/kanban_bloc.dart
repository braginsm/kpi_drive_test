import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/domain/board_column.dart';
import '../../models/network/request/indicator_request.dart';
import '../../models/network/request/save_indicator_field_request.dart';
import '../../models/network/request/response_field.dart';
import '../../models/network/request/indicator_save_fields.dart';
import '../../models/network/request/behaviour_key.dart';
import '../../models/network/request/period_key.dart';
import '../../models/domain/task_item.dart';
import '../../repositories/kanban_repository.dart';
import 'kanban_event.dart';
import 'kanban_state.dart';

class KanbanBloc extends Bloc<KanbanEvent, KanbanState> {
  final KanbanRepository repository;

  final DateTime _periodStart = DateTime(2026, 4, 1);
  final DateTime _periodEnd = DateTime(2026, 4, 30);
  final PeriodKey _periodKey = PeriodKey.month;
  final int _authUserId = 40;
  final int _requestedMoId = 42;

  KanbanBloc({required this.repository}) : super(KanbanInitial()) {
    on<LoadBoard>(_onLoadBoard);
    on<MoveTask>(_onMoveTask);
  }

  Future<void> _onLoadBoard(LoadBoard event, Emitter<KanbanState> emit) async {
    emit(KanbanLoading());
    try {
      final requestData = IndicatorRequest(
        periodStart: _periodStart,
        periodEnd: _periodEnd,
        periodKey: _periodKey,
        requestedMoId: _requestedMoId,
        behaviourKeys: {
          BehaviourKey.task,
          BehaviourKey.kpiTask,
        },
        withResult: false,
        responseFields: {
          ResponseField.name,
          ResponseField.indicatorToMoId,
          ResponseField.parentId,
          ResponseField.order,
        },
        authUserId: _authUserId,
      );

      final columns = await repository.getBoardColumns(requestData);
      emit(KanbanLoaded(columns: columns));
    } catch (e) {
      emit(const KanbanError(message: 'Failed to load board', previousColumns: []));
    }
  }

  Future<void> _onMoveTask(MoveTask event, Emitter<KanbanState> emit) async {
    if (state is! KanbanLoaded) return;

    final currentState = state as KanbanLoaded;
    final currentColumns = currentState.columns;

    List<BoardColumn> updatedColumns = List.from(currentColumns);

    int sourceColIndex = updatedColumns.indexWhere((column) => column.id == event.sourceColumnId);
    int destColIndex = updatedColumns.indexWhere((column) => column.id == event.destinationColumnId);

    if (sourceColIndex == -1 || destColIndex == -1) return;

    final sourceCol = updatedColumns[sourceColIndex];
    final taskIndex = sourceCol.tasks.indexWhere((task) => task.id == event.taskId);
    if (taskIndex == -1) return;

    final task = sourceCol.tasks[taskIndex];

    int finalInsertIndex;

    if (sourceColIndex == destColIndex) {
      if (event.destinationIndex == null || event.destinationIndex == taskIndex) return;
      final newTasks = List<TaskItem>.from(sourceCol.tasks);
      newTasks.removeAt(taskIndex);
      int insertIndex = event.destinationIndex!;
      if (insertIndex > taskIndex) insertIndex--;
      newTasks.insert(insertIndex, task);
      updatedColumns[sourceColIndex] = sourceCol.copyWith(tasks: newTasks);
      finalInsertIndex = insertIndex;
    } else {
      final newSourceTasks = List<TaskItem>.from(sourceCol.tasks)..removeAt(taskIndex);
      final newDestTasks = List<TaskItem>.from(updatedColumns[destColIndex].tasks);
      int insertIndex = event.destinationIndex ?? newDestTasks.length;
      newDestTasks.insert(insertIndex, task);

      updatedColumns[sourceColIndex] = sourceCol.copyWith(tasks: newSourceTasks);
      updatedColumns[destColIndex] = updatedColumns[destColIndex].copyWith(tasks: newDestTasks);
      finalInsertIndex = insertIndex;
    }

    emit(KanbanLoaded(columns: updatedColumns));

    try {
      final moveRequest = SaveIndicatorFieldRequest(
        periodStart: _periodStart,
        periodEnd: _periodEnd,
        periodKey: _periodKey,
        indicatorToMoId: event.taskId,
        authUserId: _authUserId,
        fieldsToSave: IndicatorSaveFields(
          parentId: event.destinationColumnId,
          order: finalInsertIndex,
        ),
      );

      await repository.moveTask(moveRequest);
    } catch (e) {
      String errorMessage = 'Could not move the task. Try again.';
      if (e is Exception) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }

      emit(KanbanError(
        message: errorMessage,
        previousColumns: currentColumns,
      ));

      emit(KanbanLoaded(columns: currentColumns));
    }
  }
}
