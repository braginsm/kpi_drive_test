import 'package:dio/dio.dart';

import '../models/domain/board_column.dart';
import '../models/domain/task_item.dart';
import '../models/network/request/indicator_request.dart';
import '../models/network/request/save_indicator_field_request.dart';
import '../models/network/response/indicator_row.dart';
import 'api_client.dart';

class KanbanRepository {
  final ApiClient apiClient;

  KanbanRepository({required this.apiClient});

  Future<List<BoardColumn>> getBoardColumns(
    IndicatorRequest requestData,
  ) async {
    try {
      final response = await apiClient.post(
        '_api/indicators/get_mo_indicators',
        data: FormData.fromMap(requestData.toMap()),
      );

      if (response.data != null &&
          response.data['DATA'] != null &&
          response.data['DATA']['rows'] != null) {
        final List<dynamic> rawRows = response.data['DATA']['rows'];
        final List<IndicatorRow> rows = rawRows
            .map((e) => IndicatorRow.fromJson(e as Map<String, dynamic>))
            .toList();

        final Set<String> allIds = rows
            .map((row) => row.indicatorToMoId)
            .toSet();

        final columnsData = rows
            .where((row) => !allIds.contains(row.parentId))
            .toList();
        columnsData.sort(
          (first, second) => first.order.compareTo(second.order),
        );

        List<BoardColumn> columns = [];

        List<IndicatorRow> findTasks(String parentId) {
          final children = rows
              .where((row) => row.parentId == parentId)
              .toList();
          children.sort((first, second) => first.order.compareTo(second.order));

          List<IndicatorRow> allTasks = [];
          for (var child in children) {
            allTasks.add(child);
            allTasks.addAll(findTasks(child.indicatorToMoId));
          }
          return allTasks;
        }

        for (var colData in columnsData) {
          final colId = colData.indicatorToMoId;
          final columnTasksData = findTasks(colId);

          final tasks = columnTasksData
              .map(
                (task) => TaskItem(
                  id: task.indicatorToMoId,
                  name: task.name,
                  description: '',
                ),
              )
              .toList();

          columns.add(BoardColumn(id: colId, name: colData.name, tasks: tasks));
        }
        return columns;
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch board data: $e');
    }
  }

  Future<void> moveTask(SaveIndicatorFieldRequest requestData) async {
    try {
      final formData = FormData();
      formData.fields.addAll(requestData.toFormDataEntries());

      await apiClient.post(
        '_api/indicators/save_indicator_instance_field',
        data: formData,
      );
    } catch (e) {
      if (e is DioException && e.message != null && e.message!.isNotEmpty) {
        throw Exception(e.message);
      }
      throw Exception('Failed to move task. Please try again.');
    }
  }
}
