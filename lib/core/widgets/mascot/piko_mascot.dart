import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum PikoPose { idle, celebrating, thinking, encouraging, sad }

/// The single official LinguAI character used throughout the product.
class PikoMascot extends StatelessWidget {
  const PikoMascot({
    super.key,
    this.pose = PikoPose.idle,
    this.size = 96,
    this.animated = true,
  });

  static const asset = 'assets/images/brand/piko_logo.svg';
  static const _brandDirectory = 'assets/images/brand';

  final PikoPose pose;
  final double size;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final motionEnabled = animated && !MediaQuery.disableAnimationsOf(context);
    final displayAsset = _poseAsset;

    final svg = Semantics(
      image: true,
      label: _semanticLabel,
      child: SvgPicture.asset(
        displayAsset,
        key: ValueKey(displayAsset),
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );

    if (!motionEnabled) return svg;

    return switch (pose) {
      PikoPose.celebrating => svg
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: -6, duration: 500.ms, curve: Curves.easeInOut),
      PikoPose.thinking => svg
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .rotate(begin: -0.02, end: 0.02, duration: 900.ms),
      PikoPose.encouraging => svg
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.04, 1.04),
            duration: 750.ms,
          ),
      PikoPose.sad => svg.animate().fadeIn(duration: 250.ms),
      PikoPose.idle => svg
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: -3, duration: 1100.ms, curve: Curves.easeInOut),
    };
  }

  String get _poseAsset => switch (pose) {
    PikoPose.celebrating => '$_brandDirectory/piko_celebrating.svg',
    PikoPose.thinking => '$_brandDirectory/piko_thinking.svg',
    PikoPose.encouraging => '$_brandDirectory/piko_encouraging.svg',
    PikoPose.sad => '$_brandDirectory/piko_sad.svg',
    PikoPose.idle => '$_brandDirectory/piko_idle.svg',
  };

  String get _semanticLabel => switch (pose) {
    PikoPose.celebrating => 'Piko celebrating your achievement',
    PikoPose.thinking => 'Piko thinking about your question',
    PikoPose.encouraging => 'Piko encouraging you to continue',
    PikoPose.sad => 'Piko offering support after a mistake',
    PikoPose.idle => 'Piko, the LinguAI learning companion',
  };
}

class PikoSpeechBubble extends StatelessWidget {
  const PikoSpeechBubble({
    super.key,
    required this.text,
    this.pose = PikoPose.encouraging,
  });

  final String text;
  final PikoPose pose;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PikoMascot(pose: pose, size: 70),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.35),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.08, end: 0),
        ),
      ],
    );
  }
}
