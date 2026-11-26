import 'package:flutter/material.dart';
import 'buddy_canvas_painter.dart';
import 'buddy_state.dart';

class BuddyAvatarWidget extends StatefulWidget {
  final BuddyState state;

  const BuddyAvatarWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<BuddyAvatarWidget> createState() => _BuddyAvatarWidgetState();
}

class _BuddyAvatarWidgetState extends State<BuddyAvatarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.35),
        borderRadius: BorderRadius.circular(28.0),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Custom Animated Vector Character
              AnimatedBuilder(
                animation: _animController,
                builder: (context, _) {
                  return SizedBox(
                    width: 76,
                    height: 76,
                    child: CustomPaint(
                      painter: BuddyCanvasPainter(
                        emotion: widget.state.emotion,
                        animationProgress: _animController.value,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              // Speech bubble
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.state.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: theme.colorScheme.onSurface,
                        ),
                  ),
                ),
              ),
            ],
          ),
          if (widget.state.isBusy) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: const LinearProgressIndicator(minHeight: 6),
            ),
          ],
        ],
      ),
    );
  }
}
