import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ShakeWidget extends StatefulWidget {
  final Widget child;
  final bool shake;
  final double shakeRange;
  final Duration duration;

  const ShakeWidget({
    super.key,
    required this.child,
    required this.shake,
    this.shakeRange = 12.0,
    this.duration = const Duration(milliseconds: 500),
  });

  @override
  State<ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<ShakeWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    if (widget.shake) {
      _triggerShake();
    }
  }

  @override
  void didUpdateWidget(covariant ShakeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.shake && !oldWidget.shake) {
      _triggerShake();
    }
  }

  void _triggerShake() {
    
    HapticFeedback.lightImpact();
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        
        
        final double progress = _controller.value;
        double offset = 0.0;
        
        if (progress > 0.0 && progress < 1.0) {
          offset = math.sin(progress * 3 * 2 * math.pi) * widget.shakeRange * (1.0 - progress);
        }

        return RepaintBoundary(
          child: Transform.translate(
            offset: Offset(offset, 0),
            child: child,
          ),
        );
      },
    );
  }
}
