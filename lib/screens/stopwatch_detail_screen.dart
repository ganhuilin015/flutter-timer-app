import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/models/stopwatch_entry.dart';
import 'package:timer/providers/stopwatch_provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/widgets/detail_screen_layout.dart';

class StopwatchDetailScreen extends StatelessWidget {
  final StopwatchEntry entry;

  const StopwatchDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StopwatchProvider>();
    final theme = context.watch<ThemeProvider>();
    final accent = theme.primary(context);
    final runningTextColor = entry.isRunning
        ? theme.onPrimary(context)
        : theme.onSurface(context);
    final lastLapTotal = entry.laps.isEmpty
        ? 0
        : entry.laps.last.totalMilliseconds;
    final currentLapMilliseconds = entry.elapsedMilliseconds - lastLapTotal;

    return DetailScreenLayout(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8),
          child: Text('Stopwatch', style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
      panelColor: theme.secondary(context),
      heightFactor: 0.86,
      centerAlignment: entry.laps.isNotEmpty
          ? Alignment.topCenter
          : Alignment.center,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name.trim().isEmpty ? 'Stopwatch' : entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: theme.onSurface(context),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Close stopwatch',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
      centerContent: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              entry.formattedTime,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: runningTextColor,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (entry.laps.isNotEmpty) ...[
            const SizedBox(height: 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: animation.drive(
                    Tween<Offset>(
                      begin: const Offset(0, 0.35),
                      end: Offset.zero,
                    ),
                  ),
                  child: child,
                ),
              ),
              child: Text(
                _formatStopwatchTime(currentLapMilliseconds),
                key: ValueKey(entry.laps.length),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: runningTextColor.withOpacity(0.78),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),

            const SizedBox(height: 23),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildLapDetails(context, entry, theme),
              ),
            ),
          ],
        ],
      ),
      bottomContent: Row(
        children: [
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: () {
                if (entry.isRunning) {
                  provider.addLap(entry.id);
                } else {
                  provider.reset(entry.id);
                }
              },
              icon: Icon(
                entry.isRunning ? Icons.flag_outlined : Icons.refresh_rounded,
              ),
              label: Text(entry.isRunning ? 'Lap' : 'Reset'),
              style: FilledButton.styleFrom(
                foregroundColor: accent,
                backgroundColor: accent.withOpacity(0.14),
                minimumSize: const Size.fromHeight(58),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () {
                if (entry.isRunning) {
                  provider.pause(entry.id);
                } else {
                  provider.start(entry.id);
                }
              },
              icon: Icon(
                entry.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(entry.isRunning ? 'Pause' : 'Start'),
              style: FilledButton.styleFrom(
                backgroundColor: accent,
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

Widget _buildLapDetails(
  BuildContext context,
  StopwatchEntry entry,
  ThemeProvider theme,
) {
  final fastestLap = entry.laps.isEmpty
      ? 0
      : entry.laps
            .map((lap) => lap.lapMilliseconds)
            .reduce((a, b) => a < b ? a : b);
  final slowestLap = entry.laps.isEmpty
      ? 0
      : entry.laps
            .map((lap) => lap.lapMilliseconds)
            .reduce((a, b) => a > b ? a : b);

  return SizedBox(
    height: 180,
    width: double.infinity,
    child: Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: animation.drive(
                Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero),
              ),
              child: child,
            ),
          ),
          child: entry.laps.isEmpty
              ? const SizedBox(key: ValueKey('no-lap-header'))
              : Column(
                  key: const ValueKey('lap-header'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, right: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 48,
                            child: _lapHeader(context, 'Lap', theme),
                          ),
                          Expanded(
                            child: _lapHeader(context, 'Lap time', theme),
                          ),
                          Expanded(
                            child: _lapHeader(context, 'Overall time', theme),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: theme.outline(context).withOpacity(0.35),
                    ),
                  ],
                ),
        ),
        Expanded(
          child: _AnimatedLapRows(
            laps: entry.laps,
            fastestLap: fastestLap,
            slowestLap: slowestLap,
            theme: theme,
          ),
        ),
      ],
    ),
  );
}

class _AnimatedLapRows extends StatefulWidget {
  final List<LapEntry> laps;
  final int fastestLap;
  final int slowestLap;
  final ThemeProvider theme;

  const _AnimatedLapRows({
    required this.laps,
    required this.fastestLap,
    required this.slowestLap,
    required this.theme,
  });

  @override
  State<_AnimatedLapRows> createState() => _AnimatedLapRowsState();
}

class _AnimatedLapRowsState extends State<_AnimatedLapRows> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _scrollController = ScrollController();
  late List<LapEntry> _displayedLaps;
  List<LapEntry>? _pendingLaps;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    _displayedLaps = widget.laps.reversed.toList();
  }

  @override
  void didUpdateWidget(covariant _AnimatedLapRows oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pendingLaps = widget.laps.reversed.toList();
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncScheduled = false;
      final incoming = _pendingLaps;
      _pendingLaps = null;
      if (incoming != null) _syncLaps(incoming);
    });
  }

  void _syncLaps(List<LapEntry> incoming) {
    var commonTail = 0;
    while (commonTail < _displayedLaps.length &&
        commonTail < incoming.length &&
        _sameLap(
          _displayedLaps[_displayedLaps.length - 1 - commonTail],
          incoming[incoming.length - 1 - commonTail],
        )) {
      commonTail++;
    }

    final listState = _listKey.currentState;
    while (_displayedLaps.length > commonTail) {
      final removed = _displayedLaps.removeAt(0);
      listState?.removeItem(
        0,
        (context, animation) => _buildLapRow(context, removed, animation),
        duration: const Duration(milliseconds: 180),
      );
    }

    final added = incoming.take(incoming.length - commonTail).toList();
    for (final lap in added.reversed) {
      _displayedLaps.insert(0, lap);
      listState?.insertItem(0, duration: const Duration(milliseconds: 320));
    }
  }

  bool _sameLap(LapEntry a, LapEntry b) =>
      a.lapNumber == b.lapNumber &&
      a.lapMilliseconds == b.lapMilliseconds &&
      a.totalMilliseconds == b.totalMilliseconds;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _scrollController,
    thumbVisibility: true,
    interactive: true,
    thickness: 4,
    radius: const Radius.circular(8),
    child: AnimatedList(
      key: _listKey,
      controller: _scrollController,
      initialItemCount: _displayedLaps.length,
      padding: const EdgeInsets.only(right: 10, top: 4),
      itemBuilder: (context, index, animation) =>
          _buildLapRow(context, _displayedLaps[index], animation),
    ),
  );

  Widget _buildLapRow(
    BuildContext context,
    LapEntry lap,
    Animation<double> animation,
  ) {
    final lapColor = lap.lapMilliseconds == widget.fastestLap
        ? widget.theme.seedColor
        : lap.lapMilliseconds == widget.slowestLap
        ? widget.theme.error(context)
        : widget.theme.onSurface(context);

    return SizeTransition(
      sizeFactor: animation,
      axisAlignment: -1,
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(
            begin: const Offset(0, 0.45),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  lap.lapNumber.toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Expanded(
                child: Text(
                  lap.formattedLap,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: lapColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  lap.formattedTotal,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: widget.theme.onSurface(context).withOpacity(0.65),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _lapHeader(BuildContext context, String label, ThemeProvider theme) {
  return Text(
    label,
    textAlign: switch (label) {
      'Lap' => TextAlign.start,
      'Lap time' => TextAlign.center,
      _ => TextAlign.end,
    },
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: theme.onSurface(context).withOpacity(0.65),
      fontWeight: FontWeight.w600,
    ),
  );
}

String _formatStopwatchTime(int milliseconds) {
  final value = milliseconds < 0 ? 0 : milliseconds;
  final minutes = value ~/ 60000;
  final seconds = (value % 60000) ~/ 1000;
  final centiseconds = (value % 1000) ~/ 10;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}.'
      '${centiseconds.toString().padLeft(2, '0')}';
}
