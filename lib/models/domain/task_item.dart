import 'package:equatable/equatable.dart';

class TaskItem extends Equatable {
  final String id;
  final String name;
  final String? description;

  const TaskItem({
    required this.id,
    required this.name,
    this.description,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Untitled Task',
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  @override
  List<Object?> get props => [id, name, description];
}
