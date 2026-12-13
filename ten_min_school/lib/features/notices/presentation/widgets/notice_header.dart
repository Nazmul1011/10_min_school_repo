import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../notice_board.dart';

class NoticeHeader extends ConsumerWidget {
  const NoticeHeader({
    required this.onMarkAllRead,
    required this.onOpenSettings,
    super.key,
  });

  /// Null while there is no list to act on. The button and badge are hidden.
  final VoidCallback? onMarkAllRead;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final unread = ref.watch(unreadCountProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(tokens.lg, tokens.sm, tokens.xs, tokens.xs),
      child: Row(
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                'notices.title'.tr(),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          if (onMarkAllRead != null && unread > 0) ...[
            SizedBox(width: tokens.sm),
            _UnreadBadge(count: unread),
          ],
          SizedBox(width: tokens.sm),
          Expanded(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: onMarkAllRead == null
                  ? null
                  : TextButton(
                      onPressed: unread == 0 ? null : onMarkAllRead,
                      child: Text(
                        'notices.mark_all_read'.tr(),
                        textAlign: TextAlign.end,
                      ),
                    ),
            ),
          ),
          IconButton(
            onPressed: onOpenSettings,
            tooltip: 'settings.title'.tr(),
            color: tokens.muted,
            icon: const Icon(Icons.filter_alt_outlined),
          ),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final number = NumberFormat.decimalPattern(
      context.locale.languageCode,
    ).format(count);

    return Semantics(
      liveRegion: true,
      label: 'notices.unread_count'.tr(args: [number]),
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(minWidth: tokens.xl),
        padding: EdgeInsets.symmetric(horizontal: tokens.sm),
        decoration: ShapeDecoration(
          color: tokens.accent,
          shape: const StadiumBorder(),
        ),
        child: Text(
          number,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: tokens.onAccent,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
