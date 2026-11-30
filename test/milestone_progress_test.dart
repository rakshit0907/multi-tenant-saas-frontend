import 'package:flutter_test/flutter_test.dart';
import 'package:saas_app/utils/milestone_progress.dart';

void main() {
  test('shows real task progress when a milestone has tasks', () {
    final result = milestoneProgress(
      taskCount: 5,
      completedTaskCount: 2,
      progress: 40,
      completed: false,
    );

    expect(result.summary, '2 of 5 tasks completed');
    expect(result.percentText, '40%');
    expect(result.value, 0.4);
  });

  test('a completed milestone without tasks shows as fully complete', () {
    final result = milestoneProgress(
      taskCount: 0,
      completedTaskCount: 0,
      progress: 0,
      completed: true,
    );

    expect(result.summary, 'Marked as completed');
    expect(result.percentText, '100%');
    expect(result.value, 1.0);
  });

  test('an active milestone without tasks shows no percentage', () {
    final result = milestoneProgress(
      taskCount: 0,
      completedTaskCount: 0,
      progress: 0,
      completed: false,
    );

    expect(result.summary, 'No tasks yet');
    expect(result.percentText, '');
    expect(result.value, 0.0);
  });
}
