import 'package:equatable/equatable.dart';
import 'package:siaheh/domain/entities/home_widget_snapshot.dart';

class HomeWidgetState extends Equatable {
  const HomeWidgetState({
    this.lastSnapshot,
    this.feedbackMessage,
    this.feedbackVersion = 0,
  });

  final HomeWidgetSnapshot? lastSnapshot;
  final String? feedbackMessage;
  final int feedbackVersion;

  HomeWidgetState copyWith({
    HomeWidgetSnapshot? lastSnapshot,
    String? feedbackMessage,
    bool clearFeedback = false,
    int? feedbackVersion,
  }) => HomeWidgetState(
    lastSnapshot: lastSnapshot ?? this.lastSnapshot,
    feedbackMessage: clearFeedback
        ? null
        : (feedbackMessage ?? this.feedbackMessage),
    feedbackVersion: feedbackVersion ?? this.feedbackVersion,
  );

  @override
  List<Object?> get props => [lastSnapshot, feedbackMessage, feedbackVersion];
}
