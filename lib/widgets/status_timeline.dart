import 'package:flutter/material.dart';

import '../models/application.dart';
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';

/// One step of the timeline.
class TimelineStep {
  final String title;
  final String subtitle;
  final bool done; // reached
  final bool current; // the application's current step
  final bool isError; // Rejected

  TimelineStep(this.title, this.subtitle,
      {this.done = false, this.current = false, this.isError = false});
}

/// Builds the steps for an application:
/// Submitted -> Approved -> Allocated, or a Rejected / Cancellation branch.
List<TimelineStep> buildTimelineSteps(Application app) {
  final submitted = 'Submitted on ${formatDate(app.createdAt)}';
  final allocatedOn = app.lastAllocation?.createdAt;
  final allocatedText =
      allocatedOn == null ? 'Bed assigned' : 'Bed assigned on ${formatDate(allocatedOn)}';
  final requestedOn = app.cancellationRequestedAt;
  final requestedText = requestedOn == null
      ? 'Waiting for admin confirmation'
      : 'Requested on ${formatDate(requestedOn)}';

  switch (app.status) {
    case AppStatus.pending:
      return [
        TimelineStep('Submitted', submitted, done: true, current: true),
        TimelineStep('Approved', 'Waiting for admin review'),
        TimelineStep('Allocated', 'A bed will be assigned after approval'),
      ];
    case AppStatus.approved:
      return [
        TimelineStep('Submitted', submitted, done: true),
        TimelineStep('Approved', 'Approved by the hostel office',
            done: true, current: true),
        TimelineStep('Allocated', 'Waiting for a bed to be assigned'),
      ];
    case AppStatus.rejected:
      return [
        TimelineStep('Submitted', submitted, done: true),
        TimelineStep('Rejected', 'You can apply again',
            done: true, current: true, isError: true),
      ];
    case AppStatus.allocated:
      return [
        TimelineStep('Submitted', submitted, done: true),
        TimelineStep('Approved', 'Approved by the hostel office', done: true),
        TimelineStep('Allocated', allocatedText, done: true, current: true),
      ];
    case AppStatus.cancellationRequested:
      return [
        TimelineStep('Submitted', submitted, done: true),
        TimelineStep('Approved', 'Approved by the hostel office', done: true),
        TimelineStep('Allocated', allocatedText, done: true),
        TimelineStep('Cancellation Requested', requestedText,
            done: true, current: true),
        TimelineStep('Cancelled', 'Bed will be released after confirmation'),
      ];
    default: // Cancelled
      return [
        TimelineStep('Submitted', submitted, done: true),
        TimelineStep('Approved', 'Approved by the hostel office', done: true),
        TimelineStep('Allocated', allocatedText, done: true),
        TimelineStep('Cancellation Requested', requestedText, done: true),
        TimelineStep('Cancelled', 'Bed released. You can apply again',
            done: true, current: true),
      ];
  }
}

/// Thin vertical line with small dots:
/// filled = done, ring = current, grey = upcoming.
class StatusTimeline extends StatelessWidget {
  final List<TimelineStep> steps;

  const StatusTimeline({super.key, required this.steps});

  static const double _dot = 10;
  static const double _ring = 14;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _ring,
                  child: Column(
                    children: [
                      // short line above the dot (none for the first step)
                      Container(
                        width: 1.5,
                        height: 4,
                        color: i == 0
                            ? AppColors.transparent
                            : (steps[i].done
                                ? AppColors.primary
                                : AppColors.border),
                      ),
                      _marker(steps[i]),
                      Expanded(
                        child: Container(
                          width: 1.5,
                          color: i == steps.length - 1
                              ? AppColors.transparent
                              : (steps[i + 1].done
                                  ? AppColors.primary
                                  : AppColors.border),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        bottom: i == steps.length - 1 ? 0 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].title,
                          style: AppText.bodyMedium.copyWith(
                            color: steps[i].isError
                                ? AppColors.rejectedFg
                                : steps[i].done
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                            fontWeight: steps[i].current
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(steps[i].subtitle, style: AppText.secondary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _marker(TimelineStep step) {
    final color = step.isError ? AppColors.rejectedFg : AppColors.primary;
    if (step.current) {
      return Container(
        width: _ring,
        height: _ring,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: color, width: 3),
        ),
      );
    }
    return SizedBox(
      width: _ring,
      height: _ring,
      child: Center(
        child: Container(
          width: _dot,
          height: _dot,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: step.done ? color : AppColors.border,
          ),
        ),
      ),
    );
  }
}
