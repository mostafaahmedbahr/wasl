import 'package:flutter/foundation.dart';

/// Position and completion of the onboarding carousel.
@immutable
class OnboardingState {
  const OnboardingState({
    required this.pageCount,
    this.index = 0,
    this.isComplete = false,
  }) : assert(pageCount > 0),
       assert(index >= 0 && index < pageCount);

  final int pageCount;
  final int index;
  final bool isComplete;

  bool get isFirst => index == 0;
  bool get isLast => index == pageCount - 1;

  OnboardingState copyWith({int? index, bool? isComplete}) {
    return OnboardingState(
      pageCount: pageCount,
      index: index ?? this.index,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}
