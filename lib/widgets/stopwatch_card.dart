import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/screens/stopwatch_detail_screen.dart';
import 'package:timer/widgets/action_card_layout.dart';
import 'package:timer/widgets/circle_button.dart';
import '../models/stopwatch_entry.dart';
import '../providers/stopwatch_provider.dart';
import 'add_stopwatch_sheet.dart';

class StopwatchCard extends StatefulWidget {
  final StopwatchEntry entry;
  const StopwatchCard({super.key, required this.entry});

  @override
  State<StopwatchCard> createState() => _StopwatchCardState();
}

class _StopwatchCardState extends State<StopwatchCard> {
  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final provider = context.read<StopwatchProvider>();
    final themeColor = context.watch<ThemeProvider>();
    final color = themeColor.primary(context);

    return ActionCardShell(
      itemId: entry.id,
      onEdit: () => _showEditSheet(context),
      onDelete: () => provider.removeStopwatch(entry.id),
      onTap: () => _openStopwatchScreen(context),
      cardColor: entry.isRunning
          ? themeColor.seedColor.withOpacity(0.1)
          : themeColor.secondary(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 66),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 5,
                      bottom: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.formattedTime,
                            style: TextStyle(
                              color: themeColor.onPrimary(context),
                              fontSize: 34,
                              fontWeight: FontWeight.w300,
                              letterSpacing: 2,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        if (entry.laps.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: color),
                              ),
                              child: Text(
                                '${entry.laps.length} lap${entry.laps.length == 1 ? '' : 's'}',
                                style: TextStyle(
                                  color: themeColor.onPrimary(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        if (entry.name.trim().isNotEmpty)
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                entry.name,
                                maxLines: 1,
                                style: TextStyle(
                                  color: themeColor.onSurface(context),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              right: 16,
              child: Center(
                child: CircleBtn(
                  icon: entry.isRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: color.withOpacity(0.2),
                  iconColor: color,
                  onTap: () {
                    if (entry.isRunning) {
                      provider.pause(entry.id);
                    } else {
                      provider.start(entry.id);
                    }
                  },
                ),
              ),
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
      builder: (_) => AddStopwatchSheet(existing: widget.entry),
    );
  }

  void _openStopwatchScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StopwatchDetailScreen(entry: widget.entry),
      ),
    );
  }
}
