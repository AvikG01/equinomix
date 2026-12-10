import 'dart:math';

import 'package:alpha/logic/skills_logic.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

class AlphaSkillBar extends StatelessWidget {
  final PlayerSkill skill;
  final double width;

  const AlphaSkillBar(this.skill, {super.key, this.width = 450.0});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Container(
          width: width,
          height: 42.0,
          padding: const EdgeInsets.only(left: 38.0, right: 16.0),
          decoration: BoxDecoration(
            color: EquinomixColors.bgSurfaceGlass,
            borderRadius: BorderRadius.circular(22.0),
            border: Border.all(color: EquinomixColors.borderGlassHover, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 10.0,
                offset: Offset(0, 3.0),
              )
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double xpWidth = max(20.0, constraints.maxWidth - 120.0);

              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    width: (constraints.maxWidth >= 200.0)
                        ? xpWidth
                        : constraints.maxWidth,
                    height: 10.0,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A121F),
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: EquinomixColors.borderGlass, width: 1.0),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: skill,
                    builder: (context, _) => TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0.0,
                        end: (skill.levelPercent * xpWidth).clamp(0.0, xpWidth),
                      ),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return Container(
                          width: max(0.0, value),
                          height: 10.0,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [EquinomixColors.cyan, EquinomixColors.emerald],
                            ),
                            borderRadius: BorderRadius.circular(20.0),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x6600E5FF),
                                blurRadius: 6.0,
                              )
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  if (constraints.maxWidth >= 200.0)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "XP ${skill.levelExp} / ${PlayerSkill.xpPerLevel}",
                        style: const TextStyle(
                          fontFamily: "JetBrains Mono",
                          fontWeight: FontWeight.w700,
                          fontSize: 12.0,
                          color: EquinomixColors.cyan,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        // Futuristic Glowing Level Badge
        Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: pi / 4,
              child: Container(
                width: 38.0,
                height: 38.0,
                decoration: BoxDecoration(
                  color: EquinomixColors.bgDark,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: EquinomixColors.cyan, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x6600E5FF),
                      blurRadius: 8.0,
                    )
                  ],
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0.0, 1.0),
              child: Text(
                skill.level.toString(),
                style: const TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w900,
                  fontSize: 16.0,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AlphaSkillBarMedium extends StatelessWidget {
  final double width;
  final PlayerSkill skill;

  const AlphaSkillBarMedium(this.skill, {super.key, this.width = 500.0});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 48.0,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: EquinomixColors.borderGlassHover, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 12.0,
            offset: Offset(0, 3.0),
          )
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double xpWidth = max(20.0, constraints.maxWidth - 190.0);

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: [
                  const Text(
                    "LVL ",
                    style: TextStyle(
                      fontFamily: "LexendMega",
                      fontWeight: FontWeight.w700,
                      fontSize: 13.0,
                      color: EquinomixColors.textSecondary,
                    ),
                  ),
                  ListenableBuilder(
                    listenable: skill,
                    builder: (context, _) => Text(
                      "${skill.level}",
                      style: const TextStyle(
                        fontFamily: "LexendMega",
                        fontWeight: FontWeight.w900,
                        fontSize: 17.0,
                        color: EquinomixColors.cyan,
                      ),
                    ).animate().scale(
                      duration: Durations.long2,
                      delay: Durations.short4,
                      begin: const Offset(1.5, 1.5),
                      end: const Offset(1.0, 1.0),
                      curve: Curves.easeOut,
                    ),
                  )
                ],
              ),
              Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  Container(
                    width: xpWidth,
                    height: 10.0,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A121F),
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: EquinomixColors.borderGlass, width: 1.0),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: skill,
                    builder: (context, _) => TweenAnimationBuilder(
                      tween: Tween<double>(
                        begin: 0.0,
                        end: (skill.levelPercent * xpWidth).clamp(0.0, xpWidth),
                      ),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => Container(
                        width: max(0.0, value),
                        height: 10.0,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [EquinomixColors.cyan, EquinomixColors.emerald],
                          ),
                          borderRadius: BorderRadius.circular(20.0),
                          boxShadow: const [
                            BoxShadow(color: Color(0x6600E5FF), blurRadius: 6.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: 120.0,
                child: ListenableBuilder(
                  listenable: skill,
                  builder: (context, _) => Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        "XP ",
                        style: TextStyle(
                          fontFamily: "JetBrains Mono",
                          fontWeight: FontWeight.w700,
                          fontSize: 12.0,
                          color: EquinomixColors.textSecondary,
                        ),
                      ),
                      AnimatedNumber<int>(
                        skill.levelExp,
                        style: const TextStyle(
                          fontFamily: "JetBrains Mono",
                          fontWeight: FontWeight.w800,
                          fontSize: 12.0,
                          color: EquinomixColors.cyan,
                        ),
                        duration: Durations.medium4,
                      ),
                      Text(
                        " / ${PlayerSkill.xpPerLevel}",
                        style: const TextStyle(
                          fontFamily: "JetBrains Mono",
                          fontWeight: FontWeight.w700,
                          fontSize: 12.0,
                          color: EquinomixColors.textMuted,
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}

class AlphaSkillBarLarge extends StatelessWidget {
  final PlayerSkill skill;
  final double width;

  const AlphaSkillBarLarge(this.skill, {super.key, this.width = 750.0});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Container(
          width: width,
          height: 55.0,
          decoration: BoxDecoration(
            color: EquinomixColors.bgSurfaceGlass,
            borderRadius: BorderRadius.circular(28.0),
            border: Border.all(color: EquinomixColors.borderGlassHover, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 15.0,
                offset: Offset(0, 4.0),
              )
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: <Widget>[
                Container(
                  height: 12.0,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A121F),
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: EquinomixColors.borderGlass, width: 1.0),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) => ListenableBuilder(
                    listenable: skill,
                    builder: (context, child) => TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0.0,
                        end: constraints.maxWidth * skill.levelPercent,
                      ),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) => Container(
                        width: value.clamp(0, constraints.maxWidth),
                        height: 12.0,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [EquinomixColors.cyan, EquinomixColors.emerald],
                          ),
                          borderRadius: BorderRadius.circular(20.0),
                          boxShadow: const [
                            BoxShadow(color: Color(0x6600E5FF), blurRadius: 8.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 20.0,
          child: Transform.translate(
            offset: const Offset(0.0, -28.0),
            child: ListenableBuilder(
              listenable: skill,
              builder: (context, child) => Text(
                "XP ${skill.levelExp} / ${PlayerSkill.xpPerLevel}",
                style: const TextStyle(
                  fontFamily: "JetBrains Mono",
                  fontWeight: FontWeight.w800,
                  fontSize: 14.0,
                  color: EquinomixColors.cyan,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 20.0,
          child: Transform.translate(
            offset: const Offset(0.0, -28.0),
            child: ListenableBuilder(
              listenable: skill,
              builder: (context, child) => Text(
                "LEVEL ${skill.level}",
                style: const TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w800,
                  fontSize: 14.0,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
