import 'package:equatable/equatable.dart';

/// Lightweight manual expense recorded from the Android Home Screen widget
/// Quick-Add overlay before the main Flutter app opens.
class QuickExpenseEntry extends Equatable {
  const QuickExpenseEntry({
    required this.id,
    required this.amountRial,
    required this.title,
    required this.categoryId,
    required this.occurredAt,
  });

  final String id;
  final int amountRial;
  final String title;
  final String categoryId;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [id, amountRial, title, categoryId, occurredAt];
}
