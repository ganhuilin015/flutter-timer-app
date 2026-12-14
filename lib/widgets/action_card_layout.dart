import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:timer/theme/app_colors.dart';

class ActionCardShell extends StatefulWidget {
  final String itemId;
  final Widget child;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;
  final Color? cardColor;
  final BorderRadius borderRadius;
  final double actionExtentRatio;

  const ActionCardShell({
    super.key,
    required this.itemId,
    required this.child,
    this.onEdit,
    required this.onDelete,
    this.onTap,
    this.cardColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.actionExtentRatio = 0.45,
  });

  @override
  State<ActionCardShell> createState() => _ActionCardShellState();
}

class _ActionCardShellState extends State<ActionCardShell>
    with SingleTickerProviderStateMixin {
  late final SlidableController _controller = SlidableController(this);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Slidable(
      key: ValueKey(widget.itemId),
      controller: _controller,
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: widget.actionExtentRatio *
            (widget.onEdit == null ? 0.55 : 1),
        children: [
          if (widget.onEdit != null)
            CustomSlidableAction(
              onPressed: (_) => widget.onEdit!(),
              backgroundColor: AppColors.edit,
              foregroundColor: theme.onPrimary(context),
              child: Icon(
                Icons.edit_rounded,
                size: 24,
                color: theme.onPrimary(context),
              ),
            ),
          CustomSlidableAction(
            onPressed: (_) => widget.onDelete(),
            backgroundColor: theme.error(context),
            foregroundColor: theme.onError(context),
            borderRadius: BorderRadius.only(
              topRight: widget.borderRadius.topRight,
              bottomRight: widget.borderRadius.bottomRight,
            ),
            child: Icon(
              Icons.delete_outline_rounded,
              size: 24,
              color: theme.onError(context),
            ),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: _controller.openEndActionPane,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: widget.cardColor ?? theme.secondary(context),
            borderRadius: widget.borderRadius,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
