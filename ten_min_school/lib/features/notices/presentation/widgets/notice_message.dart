import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../notice_view.dart';

/// The centred icon, title and hint used when there is no list to show.
class NoticeMessage extends StatelessWidget {
  const NoticeMessage.empty({super.key})
    : _icon = Icons.campaign_outlined,
      _title = 'empty.title',
      _body = 'empty.body',
      onRetry = null;

  const NoticeMessage.error({required VoidCallback this.onRetry, super.key})
    : _icon = Icons.warning_amber_rounded,
      _title = 'error.title',
      _body = 'error.body';

  const NoticeMessage.filtered(NoticeFilter filter, {super.key})
    : _icon = filter == NoticeFilter.unread
          ? Icons.done_all_rounded
          : Icons.inbox_outlined,
      _title = filter == NoticeFilter.unread
          ? 'empty.unread_title'
          : 'empty.category_title',
      _body = filter == NoticeFilter.unread
          ? 'empty.unread_body'
          : 'empty.category_body',
      onRetry = null;

  final IconData _icon;
  final String _title;
  final String _body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isError = onRetry != null;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(tokens.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: tokens.iconBox,
              backgroundColor: isError ? tokens.dangerTint : tokens.tint,
              child: Icon(
                _icon,
                size: tokens.iconBox,
                color: isError ? colors.error : tokens.accent,
              ),
            ),
            SizedBox(height: tokens.lg),
            Text(
              _title.tr(),
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: tokens.xs),
            Text(
              _body.tr(),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: tokens.muted),
            ),
            if (isError) ...[
              SizedBox(height: tokens.lg),
              FilledButton(onPressed: onRetry, child: Text('snack.retry'.tr())),
            ],
          ],
        ),
      ),
    );
  }
}
