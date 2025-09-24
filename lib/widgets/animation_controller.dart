import 'package:flutter/material.dart';

class HashAnimationController {
  final AnimationController controller;
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;
  final Animation<Offset> slideAnimation;

  HashAnimationController({
    required TickerProvider vsync,
    Duration duration = const Duration(milliseconds: 1000),
  }) : controller = AnimationController(
          duration: duration,
          vsync: vsync,
        ),
        fadeAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: AnimationController(
            duration: duration,
            vsync: vsync,
          ),
          curve: Curves.easeInOut,
        )),
        scaleAnimation = Tween<double>(
          begin: 0.8,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: AnimationController(
            duration: duration,
            vsync: vsync,
          ),
          curve: Curves.elasticOut,
        )),
        slideAnimation = Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: AnimationController(
            duration: duration,
            vsync: vsync,
          ),
          curve: Curves.easeInOut,
        ));

  void dispose() {
    controller.dispose();
  }

  Future<void> playInsertAnimation() async {
    await controller.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    await controller.reverse();
  }

  Future<void> playSearchAnimation() async {
    await controller.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    await controller.reverse();
  }

  Future<void> playDeleteAnimation() async {
    await controller.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    await controller.reverse();
  }

  Future<void> playRehashAnimation() async {
    await controller.forward();
    await Future.delayed(const Duration(milliseconds: 1000));
    await controller.reverse();
  }
}

class StepByStepAnimation {
  final List<AnimationStep> steps;
  int currentStep = 0;
  final VoidCallback? onStepComplete;
  final VoidCallback? onAnimationComplete;

  StepByStepAnimation({
    required this.steps,
    this.onStepComplete,
    this.onAnimationComplete,
  });

  Future<void> playNextStep() async {
    if (currentStep < steps.length) {
      await steps[currentStep].execute();
      currentStep++;
      onStepComplete?.call();
      
      if (currentStep >= steps.length) {
        onAnimationComplete?.call();
      }
    }
  }

  void reset() {
    currentStep = 0;
  }
}

class AnimationStep {
  final String description;
  final Duration duration;
  final VoidCallback action;

  AnimationStep({
    required this.description,
    required this.duration,
    required this.action,
  });

  Future<void> execute() async {
    action();
    await Future.delayed(duration);
  }
}

class HashVisualizationAnimations {
  static Widget buildProbingSequence(
    List<int> sequence,
    int currentIndex,
    Widget Function(int index, bool isActive, bool isCurrent) builder,
  ) {
    return Row(
      children: sequence.asMap().entries.map((entry) {
        final index = entry.key;
        final value = entry.value;
        final isActive = index <= currentIndex;
        final isCurrent = index == currentIndex;
        
        return builder(value, isActive, isCurrent);
      }).toList(),
    );
  }

  static Widget buildChainTraversal(
    List<int> path,
    int currentStep,
    Widget Function(int step, bool isActive, bool isCurrent) builder,
  ) {
    return Column(
      children: path.asMap().entries.map((entry) {
        final step = entry.key;
        final value = entry.value;
        final isActive = step <= currentStep;
        final isCurrent = step == currentStep;
        
        return builder(value, isActive, isCurrent);
      }).toList(),
    );
  }

  static Widget buildRehashTransition(
    List<RehashTransitionStep> steps,
    int currentStep,
    Widget Function(RehashTransitionStep step, bool isActive) builder,
  ) {
    return Stack(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isActive = index <= currentStep;
        
        return Positioned(
          left: step.oldPosition.dx,
          top: step.oldPosition.dy,
          child: AnimatedPositioned(
            duration: const Duration(milliseconds: 1000),
            left: isActive ? step.newPosition.dx : step.oldPosition.dx,
            top: isActive ? step.newPosition.dy : step.oldPosition.dy,
            child: builder(step, isActive),
          ),
        );
      }).toList(),
    );
  }
}

class RehashTransitionStep {
  final String key;
  final String value;
  final Offset oldPosition;
  final Offset newPosition;
  final int oldIndex;
  final int newIndex;

  RehashTransitionStep({
    required this.key,
    required this.value,
    required this.oldPosition,
    required this.newPosition,
    required this.oldIndex,
    required this.newIndex,
  });
}
