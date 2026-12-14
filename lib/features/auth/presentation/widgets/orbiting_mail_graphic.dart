import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class OrbitingMailGraphic extends StatefulWidget {
  final IconData icon;
  final bool isDark;

  const OrbitingMailGraphic({
    super.key,
    this.icon = Icons.mail_outline_rounded,
    this.isDark = false,
  });

  @override
  State<OrbitingMailGraphic> createState() => OrbitingMailGraphicState();
}

class OrbitingMailGraphicState extends State<OrbitingMailGraphic>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(); // Loops endlessly 0.0 -> 1.0 (1 full turn every 6s)
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final outerSize = context.tokens.orbitGraphicSize;
    final middleSize = outerSize * (104 / 140);
    final centerSize = outerSize * (70 / 140);
    final iconSize = outerSize * (26 / 140);
    final dotSize = (outerSize * (8 / 140)).clamp(6.0, 10.0);

    final ringColor = widget.isDark
        ? AppColors.borderGrey
        : AppColors.hairlineBorder;
    final dotColor = widget.isDark
        ? AppColors.warmIvory
        : AppColors.inkBlack;
    final badgeBg = widget.isDark
        ? AppColors.warmIvory
        : AppColors.inkBlack;
    final iconColor = widget.isDark
        ? AppColors.inkBlack
        : AppColors.pureWhite;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // 1. Rotating Outer Ring + Orbiting Dot
        RotationTransition(
          turns: _controller,
          child: SizedBox(
            width: outerSize,
            height: outerSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Outer hairline ring
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ringColor,
                      width: AppSpacing.borderThin,
                    ),
                  ),
                ),
                // Dot centered on the top stroke of the ring
                Align(
                  alignment: Alignment.topCenter,
                  child: Transform.translate(
                    offset: Offset(0, -dotSize / 2),
                    child: Container(
                      width: dotSize,
                      height: dotSize,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. Static Middle Ring
        Container(
          width: middleSize,
          height: middleSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: ringColor,
              width: AppSpacing.borderThin,
            ),
          ),
        ),

        // 3. Static Center Circle + Icon
        Container(
          width: centerSize,
          height: centerSize,
          decoration: BoxDecoration(
            color: badgeBg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon,
            color: iconColor,
            size: iconSize,
          ),
        ),
      ],
    );
  }
}
