import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/providers/timer_provider.dart';
import 'package:timer/widgets/detail_screen_layout.dart';

class TimerDetailScreen extends StatelessWidget {
  final String timerId;

  const TimerDetailScreen({super.key, required this.timerId});

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();
    final theme = context.watch<ThemeProvider>();
    final timer = timerProvider.getTimerById(timerId);

    AppBar buildAppBar(BuildContext context) => AppBar(
      automaticallyImplyLeading: false,
      title: Padding(
        padding: const EdgeInsets.only(left: 16, top: 8),
        child: Text('Timer', style: Theme.of(context).textTheme.bodyLarge),
      ),
    );

    if (timer == null) {
      return Scaffold(
        appBar: buildAppBar(context),
        body: const Center(child: Text('This timer is no longer available.')),
      );
    }

    final diameter = math.min(
      MediaQuery.sizeOf(context).width - 96,
      MediaQuery.sizeOf(context).height * 0.40,
    );

    return DetailScreenLayout(
      appBar: buildAppBar(context),
      panelColor: theme.secondary(context),
      heightFactor: 0.86,

      // Timer name and total duration at the top of the panel.
      header: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timer.name.trim().isEmpty ? 'Timer' : timer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: theme.onSurface(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  timer.formattedTotal,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: theme.onSurface(context).withOpacity(0.65),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close timer',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),

      centerContent: SizedBox(
        width: diameter,
        height: diameter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: timer.progress.clamp(0.0, 1.0).toDouble(),
                strokeWidth: 15,
                strokeCap: StrokeCap.round,
                backgroundColor: theme.outline(context).withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  timer.isRunning
                      ? theme.primary(context)
                      : timer.isFinished
                      ? Colors.transparent
                      : theme.outline(context).withOpacity(0.25),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  timer.formattedTime,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: theme.onSurface(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Reset and start/pause controls at the bottom.
      bottomContent: Row(
        children: [
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: () => timerProvider.resetTimer(timer.id),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reset'),
              style: FilledButton.styleFrom(
                foregroundColor: theme.primary(context),
                backgroundColor: theme.primary(context).withOpacity(0.14),
                minimumSize: const Size.fromHeight(58),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () {
                if (timer.isRunning) {
                  timerProvider.pauseTimer(timer.id);
                } else if (timer.isFinished) {
                  timerProvider.resetTimer(timer.id);
                  timerProvider.startTimer(timer.id);
                } else {
                  timerProvider.startTimer(timer.id);
                }
              },
              icon: Icon(
                timer.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(timer.isRunning ? 'Pause' : 'Start'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.primary(context),
                foregroundColor: theme.onPrimary(context),
                minimumSize: const Size.fromHeight(58),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
