import 'package:flutter/material.dart';

/// Slides the next quiz question in from the right as the previous one leaves
/// to the left. [child] needs a key that changes with the question.
class QuestionSwitcher extends StatelessWidget {
  final Widget child;

  const QuestionSwitcher({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (current, animation) {
        final incoming = current.key == child.key;
        final slide = Tween<Offset>(
          begin: Offset(incoming ? 1 : -1, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOut),
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: current),
        );
      },
      child: child,
    );
  }
}
