import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice.dart';
import '../notice_time.dart';

/// Unread is shown four ways: the word "New", a bold title, full-strength text
/// and a tinted card. Only the last one needs colour vision.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.serverTime,
    required this.isOpen,
    required this.onTap,
    required this.onSwipe,
    required this.onOpenLink,
    super.key,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool isOpen;
  final VoidCallback onTap;
  final VoidCallback onSwipe;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final language = context.locale.languageCode;
    final isRead = notice.isRead;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.radius),
      side: BorderSide(
        color: isRead
            ? colors.outlineVariant
            : colors.primary.withValues(alpha: 0.35),
      ),
    );
    final swipeLabel = (isRead ? 'notices.mark_unread' : 'notices.mark_read')
        .tr();

    return Dismissible(
      key: ValueKey(notice.id),
      // The card changes state and slides back. It is never removed by a swipe.
      confirmDismiss: (_) async {
        onSwipe();
        return false;
      },
      background: _SwipeBackground(
        label: swipeLabel,
        isRead: isRead,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeBackground(
        label: swipeLabel,
        isRead: isRead,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: Material(
        color: isRead ? colors.surface : _unreadSurface(tokens, colors),
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              expanded: isOpen,
              value: (isRead ? 'notices.read' : 'notices.unread').tr(),
              // Screen readers can't swipe a card, so offer the same action.
              customSemanticsActions: {
                CustomSemanticsAction(label: swipeLabel): onSwipe,
              },
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsets.all(tokens.md),
                  child: Row(
                    children: [
                      _CategoryIcon(category: notice.category, isRead: isRead),
                      SizedBox(width: tokens.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.title(language),
                              style: text.titleMedium?.copyWith(
                                color: isRead ? tokens.muted : colors.onSurface,
                                fontWeight: isRead
                                    ? FontWeight.w400
                                    : FontWeight.w700,
                              ),
                            ),
                            _Meta(notice: notice, serverTime: serverTime),
                          ],
                        ),
                      ),
                      if (!isRead) ...[
                        SizedBox(width: tokens.sm),
                        const _NewLabel(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: isOpen
                  ? _Body(notice: notice, onOpenLink: onOpenLink)
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  /// A lighter wash than the icon box, so the box still reads on top of it.
  static Color _unreadSurface(AppTokens tokens, ColorScheme colors) =>
      Color.lerp(colors.surface, tokens.tint, 0.5)!;
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category, required this.isRead});

  final NoticeCategory category;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: tokens.iconBox,
      height: tokens.iconBox,
      decoration: BoxDecoration(
        color: tokens.tint.withValues(alpha: isRead ? 0.5 : 1),
        borderRadius: BorderRadius.circular(tokens.md),
      ),
      child: Icon(switch (category) {
        NoticeCategory.exams => Icons.campaign_outlined,
        NoticeCategory.classes => Icons.videocam_outlined,
        NoticeCategory.general => Icons.description_outlined,
      }, color: isRead ? tokens.muted : tokens.accent),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.notice, required this.serverTime});

  final Notice notice;
  final DateTime serverTime;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final time = noticeTime(
      notice.publishedAt,
      serverTime,
      context.locale.languageCode,
    );
    return Row(
      children: [
        Flexible(
          child: Text(
            '$time · ${'filter.${notice.category.name}'.tr()}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (notice.link != null) ...[
          SizedBox(width: tokens.xs),
          Icon(Icons.attach_file_rounded, size: 14, color: tokens.muted),
        ],
      ],
    );
  }
}

class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    // The card already says "Unread" to screen readers.
    return ExcludeSemantics(
      child: Text(
        'notices.new'.tr(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: context.tokens.accent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.notice, required this.onOpenLink});

  final Notice notice;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final link = notice.link;
    return Padding(
      // Lines the text up with the title, past the icon.
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.md + tokens.iconBox + tokens.md,
        0,
        tokens.md,
        tokens.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(
              notice.body(context.locale.languageCode),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (link != null)
            Padding(
              padding: EdgeInsets.only(top: tokens.xs),
              child: ActionChip(
                avatar: Icon(Icons.attach_file_rounded, color: tokens.accent),
                label: Text('notices.open_link'.tr()),
                labelStyle: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: tokens.accent),
                onPressed: () => onOpenLink(link),
              ),
            ),
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.label,
    required this.isRead,
    required this.alignment,
  });

  final String label;
  final bool isRead;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: tokens.lg),
      decoration: BoxDecoration(
        color: tokens.accent,
        borderRadius: BorderRadius.circular(tokens.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRead
                ? Icons.mark_email_unread_outlined
                : Icons.mark_email_read_outlined,
            color: tokens.onAccent,
          ),
          SizedBox(width: tokens.sm),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: tokens.onAccent),
          ),
        ],
      ),
    );
  }
}
