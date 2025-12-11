import 'package:flutter/material.dart';
import 'package:a_s_office_web/widgets/page_flip_animation.dart';

class AnimatedCatalogPage extends StatefulWidget {
  final Widget child;
  final int pageNumber;
  final bool isFlipping;
  final bool isFlippingForward;
  final VoidCallback? onAnimationComplete;

  const AnimatedCatalogPage({
    super.key,
    required this.child,
    required this.pageNumber,
    this.isFlipping = false,
    this.isFlippingForward = true,
    this.onAnimationComplete,
  });

  @override
  State<AnimatedCatalogPage> createState() => _AnimatedCatalogPageState();
}

class _AnimatedCatalogPageState extends State<AnimatedCatalogPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  Widget? _previousChild;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    ));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isAnimating = false;
          _previousChild = null;
        });
        _controller.reset();
        widget.onAnimationComplete?.call();
      }
    });
  }

  @override
  void didUpdateWidget(AnimatedCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.pageNumber != widget.pageNumber && !_isAnimating) {
      setState(() {
        _previousChild = oldWidget.child;
        _isAnimating = true;
      });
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
    if (!_isAnimating) {
      return _buildNormalPage();
    }

    return _buildAnimatedPage();
  }

  Widget _buildNormalPage() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: widget.child,
    );
  }

  Widget _buildAnimatedPage() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final isFirstHalf = _rotationAnimation.value < 0.5;
        final showPrevious = isFirstHalf && _previousChild != null;
        
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3 * _rotationAnimation.value),
                  spreadRadius: 2,
                  blurRadius: 8 + (10 * _rotationAnimation.value),
                  offset: Offset(
                    widget.isFlippingForward 
                        ? -5 * _rotationAnimation.value 
                        : 5 * _rotationAnimation.value,
                    3,
                  ),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildFlippingContent(showPrevious),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFlippingContent(bool showPrevious) {
    final rotationY = widget.isFlippingForward 
        ? _rotationAnimation.value * 3.14159 
        : -_rotationAnimation.value * 3.14159;

    return Transform(
      alignment: widget.isFlippingForward 
          ? Alignment.centerLeft 
          : Alignment.centerRight,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // perspective
        ..rotateY(rotationY),
      child: showPrevious 
          ? _previousChild 
          : Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(3.14159),
              child: widget.child,
            ),
    );
  }
}