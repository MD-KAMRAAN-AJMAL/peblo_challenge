import 'package:flutter/material.dart';
import '../services/haptic_service.dart';

/// Duolingo-style click button with depth animation.
class BouncyButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color color;
  final Color shadowColor;
  final double height;
  final double depth;
  final double borderRadius;

  const BouncyButton({
    super.key,
    required this.onPressed,
    required this.child,
    required this.color,
    required this.shadowColor,
    this.height = 54,
    this.depth = 6,
    this.borderRadius = 20,
  });

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 60),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
      _controller.forward();
      HapticService.lightImpact(); // Encapsulated service call
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null && _isPressed) {
      _controller.reverse().then((_) {
        if (mounted) {
          setState(() => _isPressed = false);
          widget.onPressed!();
        }
      });
    }
  }

  void _handleTapCancel() {
    if (widget.onPressed != null && _isPressed) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double activeDepth = widget.onPressed == null ? 2 : widget.depth;
    final Color buttonColor = widget.onPressed == null
        ? widget.color.withValues(alpha: 0.5)
        : widget.color;
    final Color bottomShadowColor = widget.onPressed == null
        ? widget.shadowColor.withValues(alpha: 0.3)
        : widget.shadowColor;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final double translation = _controller.value * activeDepth;
          return SizedBox(
            height: widget.height + activeDepth,
            child: Stack(
              children: [
                // 3D Shadow layer
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: widget.height,
                  child: Container(
                    decoration: BoxDecoration(
                      color: bottomShadowColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                    ),
                  ),
                ),
                // Main Button layer
                Positioned(
                  top: translation,
                  left: 0,
                  right: 0,
                  height: widget.height,
                  child: Container(
                    decoration: BoxDecoration(
                      color: buttonColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1.5,
                      ),
                    ),
                    child: Center(child: widget.child),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
