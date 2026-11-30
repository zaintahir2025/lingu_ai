import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum LumiPose { idle, happy, thinking }

enum AppCharacter { lumi, kiko, sora, toby }

class CharacterMascot extends StatefulWidget {
  final AppCharacter character;
  final LumiPose pose;
  final double size;
  final bool animate;

  const CharacterMascot({
    super.key,
    this.character = AppCharacter.lumi,
    this.pose = LumiPose.idle,
    this.size = 76,
    this.animate = true,
  });

  @override
  State<CharacterMascot> createState() => _CharacterMascotState();
}

class _CharacterMascotState extends State<CharacterMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asset = switch (widget.character) {
      AppCharacter.kiko => 'assets/images/brand/kiko.svg',
      AppCharacter.sora => 'assets/images/brand/sora.svg',
      AppCharacter.toby => 'assets/images/brand/toby.svg',
      AppCharacter.lumi => switch (widget.pose) {
        LumiPose.happy => 'assets/images/brand/lumi_happy.svg',
        LumiPose.thinking => 'assets/images/brand/lumi_thinking.svg',
        LumiPose.idle => 'assets/images/brand/lumi_idle.svg',
      },
    };

    final svg = SvgPicture.asset(
      asset,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
    );

    if (!widget.animate) return svg;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offset = -4.0 * Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, offset),
          child: child,
        );
      },
      child: svg,
    );
  }
}

class LumiMascot extends StatelessWidget {
  final LumiPose pose;
  final double size;

  const LumiMascot({
    super.key,
    this.pose = LumiPose.idle,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    return CharacterMascot(
      character: AppCharacter.lumi,
      pose: pose,
      size: size,
    );
  }
}
