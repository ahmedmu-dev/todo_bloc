import 'package:hive/hive.dart';

import '../../domain/entities/task.dart';

/// Hive-backed data model for storing [Task] entities locally.
class TaskModel {
  final String id;
  final String title;
  final bool isCompleted;
  final TaskDay day;
  final DateTime createdAt;
  final DateTime? completedAt;

  const TaskModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.day,
    required this.createdAt,
    this.completedAt,
  });

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      isCompleted: isCompleted,
      day: day,
      createdAt: createdAt,
      completedAt: completedAt,
    );
  }

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      isCompleted: task.isCompleted,
      day: task.day,
      createdAt: task.createdAt,
      completedAt: task.completedAt,
    );
  }
}

/// Manual Hive type adapter for [TaskModel].
///
/// This avoids the need for code generation while keeping the data layer
/// independent from the domain entities.
class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final id = reader.readString();
    final title = reader.readString();
    final isCompleted = reader.readBool();
    final dayIndex = reader.readInt();
    final createdAt = reader.read() as DateTime;
    final hasCompletedAt = reader.readBool();
    final completedAt = hasCompletedAt ? reader.read() as DateTime : null;

    final day = TaskDay.values[dayIndex];

    return TaskModel(
      id: id,
      title: title,
      isCompleted: isCompleted,
      day: day,
      createdAt: createdAt,
      completedAt: completedAt,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..writeBool(obj.isCompleted)
      ..writeInt(obj.day.index)
      ..write(obj.createdAt)
      ..writeBool(obj.completedAt != null);

    if (obj.completedAt != null) {
      writer.write(obj.completedAt!);
    }
  }
}
