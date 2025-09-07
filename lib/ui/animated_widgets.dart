import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment( -0.6, -1.0),
          end: Alignment(0.8, 1.0),
          colors: [
            Color(0xFF6D5DF6), // indigo/violet
            Color(0xFF3EC7E0), // aqua
          ],
        ),
      ),
      child: child,
    );
  }
}

class AnimatedCardIn extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  const AnimatedCardIn({super.key, required this.child, this.duration = const Duration(milliseconds: 400), this.curve = Curves.easeOutCubic});

  @override
  State<AnimatedCardIn> createState() => _AnimatedCardInState();
}

class _AnimatedCardInState extends State<AnimatedCardIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)..forward();
    _opacity = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 1.0, curve: Curves.easeOut));
    _offset = Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}

class BounceButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  const BounceButton({super.key, required this.child, this.onPressed});

  @override
  State<BounceButton> createState() => _BounceButtonState();
}

class _BounceButtonState extends State<BounceButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 1 - (_controller.value * 0.06);
          return Transform.scale(scale: scale, child: child);
        },
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(colors: [Color(0xFF44C8F4), Color(0xFF2FB3E2)]),
            boxShadow: const [
              BoxShadow(color: Color(0x3344C8F4), blurRadius: 16, offset: Offset(0, 8)),
            ],
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}


