import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/widgets/action_card_layout.dart';
import 'package:timer/widgets/circle_button.dart';
import '../models/timer_item.dart';
import '../providers/timer_provider.dart';
import '../screens/timer_detail_screen.dart';
import 'add_timer_sheet.dart';

class TimerCard extends StatelessWidget {
  final TimerItem timer;

  const TimerCard({super.key, required this.timer});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TimerProvider>();
    final theme = context.watch<ThemeProvider>();
    final primary = theme.primary(context);

    return ActionCardShell(
      itemId: timer.id,
      onEdit: () => _showEditSheet(context),
      onDelete: () => provider.removeTimer(timer.id),
      onTap: () => _openTimerScreen(context),
      cardColor: timer.isRunning
          ? theme.seedColor.withOpacity(0.1)
          : theme.secondary(context),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: timer.progress.clamp(0.0, 1.0).toDouble(),
                      strokeWidth: 6,
                      strokeCap: StrokeCap.round,
                      backgroundColor: theme.outline(context).withOpacity(0.25),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        timer.isRunning
                            ? primary
                            : timer.isFinished
                                ? Colors.transparent
                                : theme.outline(context).withOpacity(0.25),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        timer.formattedTime,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: theme.onSurface(context)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 12,
                  left: 16,
                  right: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (timer.name.trim().isNotEmpty)
                      Text(
                        timer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: theme.onSurface(context)),
                      ),
                    const SizedBox(height: 5),
                    Text(
                      timer.formattedTotal,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: theme.onSurface(context).withOpacity(0.6),
                          ),
                    ),
                  ],
                ),
              ),
            ),
            CircleBtn(
              icon: timer.isRunning
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              color: primary.withOpacity(0.2),
              iconColor: primary,
              onTap: () {
                if (timer.isRunning) {
                  provider.pauseTimer(timer.id);
                } else if (timer.isFinished) {
                  provider.resetTimer(timer.id);
                  provider.startTimer(timer.id);
                } else {
                  provider.startTimer(timer.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTimerSheet(existing: timer),
    );
  }

  void _openTimerScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimerDetailScreen(timerId: timer.id),
      ),
    );
  }
}
