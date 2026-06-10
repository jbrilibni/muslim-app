import 'package:flutter/material.dart';

class FadePageWrapper extends StatefulWidget {
  final Widget child;

  const FadePageWrapper({super.key, required this.child});

  @override
  State<FadePageWrapper> createState() => _FadePageWrapperState();
}

class _FadePageWrapperState extends State<FadePageWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> opacity;

  @override
  void initState() {
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    opacity = Tween(begin: 0.0, end: 1.0).animate(controller);

    controller.forward();
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: opacity,
      child: widget.child,
    );
  }
}