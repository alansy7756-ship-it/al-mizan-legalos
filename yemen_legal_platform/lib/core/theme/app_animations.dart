import 'package:flutter/widgets.dart';
import 'app_theme.dart';

class FadeIn extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final Duration duration;
  final Curve curve;
  final Offset? slideOffset;

  const FadeIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.duration = AppTheme.normalDuration,
    this.curve = AppTheme.defaultCurve,
    this.slideOffset,
  });

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset>? _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _controller, curve: widget.curve);
    if (widget.slideOffset != null) {
      _slide = Tween<Offset>(
        begin: widget.slideOffset,
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    }
    if (widget.delayMs > 0) {
      Future.delayed(Duration(milliseconds: widget.delayMs), _controller.forward);
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_slide != null) {
      return FadeTransition(
        opacity: _opacity,
        child: SlideTransition(position: _slide!, child: widget.child),
      );
    }
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}

class StaggeredList extends StatelessWidget {
  final List<Widget> children;
  final int baseDelayMs;
  final int staggerMs;

  const StaggeredList({
    super.key,
    required this.children,
    this.baseDelayMs = 50,
    this.staggerMs = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < children.length; i++)
          FadeIn(
            delayMs: baseDelayMs + (i * staggerMs),
            slideOffset: const Offset(0, 0.1),
            child: children[i],
          ),
      ],
    );
  }
}

class AnimatedCounter extends StatefulWidget {
  final int target;
  final TextStyle? style;

  const AnimatedCounter({super.key, required this.target, this.style});

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _display = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.addListener(() {
      setState(() {
        _display = (_animation.value * widget.target).round();
      });
    });
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text('$_display', style: widget.style);
  }
}
