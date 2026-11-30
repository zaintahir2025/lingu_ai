import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum LumiPose { idle, happy, thinking }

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
    final asset = switch (pose) {
      LumiPose.happy => 'assets/images/brand/lumi_happy.svg',
      LumiPose.thinking => 'assets/images/brand/lumi_thinking.svg',
      LumiPose.idle => 'assets/images/brand/lumi_idle.svg',
    };

    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
