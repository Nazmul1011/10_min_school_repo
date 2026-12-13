import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../notice_view.dart';

class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final active = ref.watch(activeFilterProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.lg, vertical: tokens.xs),
      child: Wrap(
        spacing: tokens.sm,
        children: [
          for (final filter in NoticeFilter.values)
            ChoiceChip(
              label: Text('filter.${filter.name}'.tr()),
              selected: filter == active,
              onSelected: (_) =>
                  ref.read(activeFilterProvider.notifier).select(filter),
            ),
        ],
      ),
    );
  }
}
