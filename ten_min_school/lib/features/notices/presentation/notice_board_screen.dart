import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_tokens.dart';
import '../../settings/presentation/settings_sheet.dart';
import '../domain/notice.dart';
import 'notice_board.dart';
import 'notice_view.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_filter_bar.dart';
import 'widgets/notice_header.dart';
import 'widgets/notice_message.dart';
import 'widgets/notice_skeleton.dart';

class NoticeBoardScreen extends ConsumerStatefulWidget {
  const NoticeBoardScreen({super.key});

  @override
  ConsumerState<NoticeBoardScreen> createState() => _NoticeBoardScreenState();
}

class _NoticeBoardScreenState extends ConsumerState<NoticeBoardScreen> {
  final _refreshIndicator = GlobalKey<RefreshIndicatorState>();

  NoticeBoard get _board => ref.read(noticeBoardProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(noticeBoardProvider);
    final feed = board.isLoading || board.hasError ? null : board.value;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            NoticeHeader(
              onMarkAllRead: feed == null || feed.notices.isEmpty
                  ? null
                  : _markAllRead,
              onOpenSettings: () => showSettingsSheet(
                context,
                onReload: () => ref.invalidate(noticeBoardProvider),
              ),
            ),
            Expanded(
              child: board.isLoading
                  ? const NoticeSkeleton()
                  : feed == null
                  ? NoticeMessage.error(
                      onRetry: () => ref.invalidate(noticeBoardProvider),
                    )
                  : RefreshIndicator(
                      key: _refreshIndicator,
                      onRefresh: _refresh,
                      child: _NoticeList(
                        feed: feed,
                        onTap: _open,
                        onSwipe: _swipe,
                        onOpenLink: _openLink,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(Notice notice) {
    final opened = ref.read(openNoticeProvider.notifier).toggle(notice.id);
    if (opened) _setRead(notice.id, isRead: true);
  }

  void _swipe(Notice notice) {
    final isRead = !notice.isRead;
    _setRead(notice.id, isRead: isRead);
    _showSnack(
      isRead ? 'snack.marked_read' : 'snack.marked_unread',
      action: 'snack.undo',
      onAction: () => _setRead(notice.id, isRead: !isRead),
    );
  }

  Future<void> _setRead(String id, {required bool isRead}) async {
    if (await _board.setRead(id, isRead: isRead)) return;
    _showSnack(
      isRead ? 'snack.read_failed' : 'snack.unread_failed',
      action: 'snack.retry',
      onAction: () => _setRead(id, isRead: isRead),
    );
  }

  Future<void> _markAllRead() async {
    if (await _board.markAllRead()) return;
    _showSnack(
      'snack.read_all_failed',
      action: 'snack.retry',
      onAction: _markAllRead,
    );
  }

  Future<void> _refresh() async {
    if (await _board.refresh()) return;
    _showSnack(
      'snack.refresh_failed',
      action: 'snack.retry',
      onAction: () => _refreshIndicator.currentState?.show(),
    );
  }

  Future<void> _openLink(Uri link) async {
    var opened = false;
    try {
      opened = await launchUrl(link, mode: LaunchMode.externalApplication);
    } on Exception {
      // Reported below, the same as a plain "no".
    }
    if (!opened) _showSnack('snack.link_failed');
  }

  void _showSnack(String message, {String? action, VoidCallback? onAction}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message.tr()),
          duration: const Duration(seconds: 6),
          persist: false,
          action: action == null
              ? null
              : SnackBarAction(label: action.tr(), onPressed: onAction!),
        ),
      );
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList({
    required this.feed,
    required this.onTap,
    required this.onSwipe,
    required this.onOpenLink,
  });

  final NoticeFeed feed;
  final ValueChanged<Notice> onTap;
  final ValueChanged<Notice> onSwipe;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final notices = ref.watch(visibleNoticesProvider);
    final openId = ref.watch(openNoticeProvider);

    return CustomScrollView(
      // Lets a short or empty list be pulled to refresh too.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (feed.notices.isNotEmpty)
          const SliverToBoxAdapter(child: NoticeFilterBar()),
        if (notices.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: feed.notices.isEmpty
                ? const NoticeMessage.empty()
                : NoticeMessage.filtered(ref.watch(activeFilterProvider)),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              tokens.lg,
              tokens.xs,
              tokens.lg,
              tokens.xl + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList.separated(
              itemCount: notices.length,
              separatorBuilder: (_, _) => SizedBox(height: tokens.md),
              itemBuilder: (context, index) {
                final notice = notices[index];
                return NoticeCard(
                  key: ValueKey(notice.id),
                  notice: notice,
                  serverTime: feed.serverTime,
                  isOpen: notice.id == openId,
                  onTap: () => onTap(notice),
                  onSwipe: () => onSwipe(notice),
                  onOpenLink: onOpenLink,
                );
              },
            ),
          ),
      ],
    );
  }
}
