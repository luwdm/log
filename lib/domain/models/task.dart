import 'package:equatable/equatable.dart';

/// A task of the work log.
class const Task({
  required final int id,
  required final String title,

  /// When the task was completed, or null if the task is still open.
  final DateTime? completedAt,
}) with Equatable {
  bool get isCompleted => completedAt != null;

  @override
  List<Object?> get props => [id, title, completedAt];
}
