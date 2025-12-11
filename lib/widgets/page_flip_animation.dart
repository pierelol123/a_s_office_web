import 'package:flutter/material.dart';
import 'dart:math' as math;

class PageFlipAnimation extends StatefulWidget {
  final Widget currentPage;
  final Widget? nextPage;
  final Duration duration;
  final bool isFlippingForward;
  final VoidCallback? onAnimationComplete;

  const PageFlipAnimation({
    super.key,
    required this.currentPage,
    this.nextPage,
    this.duration = const Duration(milliseconds: 800),
    required this.isFlippingForward,
    this.onAnimationComplete,
  });

  @override
  State<PageFlipAnimation> createState() => _PageFlipAnimationState();
}

class _PageFlipAnimationState extends State<PageFlipAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _flipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    ));

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void startAnimation() {
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flipAnimation,
      builder: (context, child) {
        final isFirstHalf = _flipAnimation.value < 0.5;
        final currentWidget = isFirstHalf ? widget.currentPage : (widget.nextPage ?? widget.currentPage);
        
        return Transform(
          alignment: widget.isFlippingForward ? Alignment.centerLeft : Alignment.centerRight,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // Add perspective
            ..rotateY(widget.isFlippingForward 
                ? _flipAnimation.value * math.pi 
                : -_flipAnimation.value * math.pi),
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2 * _flipAnimation.value),
                  blurRadius: 10 * _flipAnimation.value,
                  offset: Offset(
                    widget.isFlippingForward ? -5 * _flipAnimation.value : 5 * _flipAnimation.value,
                    0,
                  ),
                ),
              ],
            ),
            child: isFirstHalf 
                ? currentWidget 
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: currentWidget,
                  ),
          ),
        );
      },
    );
  }
}

class PageFlipController {
  _PageFlipAnimationState? _state;

  void _attach(_PageFlipAnimationState state) {
    _state = state;
  }

  void _detach() {
    _state = null;
  }

  void flip() {
    _state?.startAnimation();
  }
}