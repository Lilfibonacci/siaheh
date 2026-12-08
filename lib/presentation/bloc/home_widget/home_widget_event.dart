import 'package:equatable/equatable.dart';
import 'package:siaheh/domain/entities/home_widget_snapshot.dart';

sealed class HomeWidgetEvent extends Equatable {
  const HomeWidgetEvent();

  @override
  List<Object?> get props => const [];
}

final class HomeWidgetSyncRequested extends HomeWidgetEvent {
  const HomeWidgetSyncRequested(this.snapshot);

  final HomeWidgetSnapshot snapshot;

  @override
  List<Object?> get props => [snapshot];
}

final class HomeWidgetPinRequested extends HomeWidgetEvent {
  const HomeWidgetPinRequested();
}

final class HomeWidgetFeedbackCleared extends HomeWidgetEvent {
  const HomeWidgetFeedbackCleared();
}
