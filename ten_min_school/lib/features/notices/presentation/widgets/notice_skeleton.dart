import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';

/// Placeholder rows with the same shape as the list, so nothing jumps when the
/// notices arrive. They pulse gently unless the phone asks for less motion.
class NoticeSkeleton extends StatefulWidget {
  const NoticeSkeleton({super.key});

  @override
  State<NoticeSkeleton> createState() => _NoticeSkeletonState();
}

class _NoticeSkeletonState extends State<NoticeSkeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      label: 'notices.loading'.tr(),
      liveRegion: true,
      child: FadeTransition(
        opacity: _pulse,
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(tokens.lg),
          itemCount: 6,
          separatorBuilder: (_, _) => SizedBox(height: tokens.lg),
          itemBuilder: (_, _) => const _SkeletonRow(),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    Widget bar(double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: tokens.md,
        decoration: ShapeDecoration(
          color: tokens.skeleton,
          shape: const StadiumBorder(),
        ),
      ),
    );

    return Row(
      children: [
        Container(
          width: tokens.iconBox + tokens.lg,
          height: tokens.iconBox + tokens.lg,
          decoration: BoxDecoration(
            color: tokens.skeleton,
            borderRadius: BorderRadius.circular(tokens.radius),
          ),
        ),
        SizedBox(width: tokens.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(0.9),
              SizedBox(height: tokens.sm),
              bar(0.55),
            ],
          ),
        ),
      ],
    );
  }
}
