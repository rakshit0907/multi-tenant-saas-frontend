/// What a milestone card should show for its progress.
class MilestoneProgress {
  const MilestoneProgress({
    required this.summary,
    required this.percentText,
    required this.value,
  });

  final String summary;
  final String percentText;
  final double value;
}

MilestoneProgress milestoneProgress({
  required int taskCount,
  required int completedTaskCount,
  required int progress,
  required bool completed,
}) {
  if (taskCount > 0) {
    return MilestoneProgress(
      summary: '$completedTaskCount of $taskCount tasks completed',
      percentText: '$progress%',
      value: progress.clamp(0, 100) / 100.0,
    );
  }

  if (completed) {
    return const MilestoneProgress(
      summary: 'Marked as completed',
      percentText: '100%',
      value: 1.0,
    );
  }

  return const MilestoneProgress(
    summary: 'No tasks yet',
    percentText: '',
    value: 0.0,
  );
}
