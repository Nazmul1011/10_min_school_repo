import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import 'notice_board.dart';

part 'notice_view.g.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice notice) => switch (this) {
    all => true,
    unread => !notice.isRead,
    exams => notice.category == NoticeCategory.exams,
    classes => notice.category == NoticeCategory.classes,
    general => notice.category == NoticeCategory.general,
  };
}

@Riverpod(keepAlive: true)
class ActiveFilter extends _$ActiveFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) => state = filter;
}

/// The id of the expanded notice. Only one is open at a time.
@Riverpod(keepAlive: true)
class OpenNotice extends _$OpenNotice {
  static const doubleTapGuard = Duration(milliseconds: 300);

  Timer? _guard;

  @override
  String? build() {
    ref.watch(activeFilterProvider); // Changing the filter closes the notice.
    ref.onDispose(() => _guard?.cancel());
    return null;
  }

  /// Returns true if this tap opened the notice. A second tap on the same
  /// notice within [doubleTapGuard] is ignored, so a double tap doesn't open
  /// and shut it.
  bool toggle(String id) {
    final isSecondTap = id == state && (_guard?.isActive ?? false);
    if (isSecondTap) return false;
    _guard?.cancel();
    _guard = Timer(doubleTapGuard, () {});
    state = state == id ? null : id;
    return state == id;
  }
}

@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices =
      ref.watch(noticeBoardProvider).value?.notices ?? const <Notice>[];
  final filter = ref.watch(activeFilterProvider);
  final openId = ref.watch(openNoticeProvider);
  return [
    for (final notice in notices)
      // Opening a notice marks it read. Under the Unread filter it would vanish
      // while being read, so the open one stays until it is closed.
      if (filter.matches(notice) || notice.id == openId) notice,
  ];
}
