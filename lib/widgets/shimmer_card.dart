import 'package:material_ui/material_ui.dart';

/// One-shot light-reflection sweep card used on Encyclopedia & Hero badges.
/// Runs a single smooth diagonal highlight pass whenever [triggerKey] changes
/// (no infinite ticker loop, so battery and widget tests stay fast).
class ShimmerCard extends StatefulWidget {
  const ShimmerCard({
    super.key,
    required this.child,
    this.triggerKey,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
  });

  final Widget child;
  final Object? triggerKey;
  final BorderRadius borderRadius;

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant ShimmerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerKey != oldWidget.triggerKey) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  if (_controller.isCompleted || _controller.isDismissed) {
                    return const SizedBox.shrink();
                  }
                  final t = Curves.easeOut.transform(_controller.value);
                  final beginX = -1.5 + t * 3.0;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(beginX - 0.35, -0.8),
                        end: Alignment(beginX + 0.35, 0.8),
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(alpha: 0.28),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
