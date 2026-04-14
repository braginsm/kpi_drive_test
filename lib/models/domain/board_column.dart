import 'package:equatable/equatable.dart';
import 'task_item.dart';

class BoardColumn extends Equatable {
  final String id;
  final String name;
  final List<TaskItem> tasks;

  const BoardColumn({
    required this.id,
    required this.name,
    this.tasks = const [],
  });

  factory BoardColumn.fromJson(Map<String, dynamic> json) {
    return BoardColumn(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Untitled Column',
      tasks: (json['tasks'] as List<dynamic>?)
              ?.map((taskJson) => TaskItem.fromJson(taskJson as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tasks': tasks.map((task) => task.toJson()).toList(),
    };
  }

  BoardColumn copyWith({
    String? id,
    String? name,
    List<TaskItem>? tasks,
  }) {
    return BoardColumn(
      id: id ?? this.id,
      name: name ?? this.name,
      tasks: tasks ?? this.tasks,
    );
  }

  @override
  List<Object?> get props => [id, name, tasks];
}
