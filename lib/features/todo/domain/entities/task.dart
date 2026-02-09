/// Represents the logical day a task belongs to.
///
/// The app focuses on a simple flow: tasks for "today" and tasks for "tomorrow".
/// We model that explicitly instead of storing arbitrary calendar dates in the
/// domain layer.
enum TaskDay { today, tomorrow }

/// Core task entity used throughout the domain and presentation layers.
///
/// This entity is pure Dart and contains no framework-specific concepts.
class Task {
  final String id;
  final String title;
  final bool isCompleted;
  final TaskDay day;
  final DateTime createdAt;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.day,
    required this.createdAt,
    this.completedAt,
  });

  /// Creates a copy of this task with the given fields replaced.
  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    TaskDay? day,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      day: day ?? this.day,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
