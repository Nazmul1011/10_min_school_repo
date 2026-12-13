import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_repository.dart';

part 'notice_board.g.dart';

/// The data layer is plugged in from bootstrap, so nothing here imports it.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) =>
    throw UnimplementedError('Overridden in bootstrap');

/// Holds the notices and every change to their read state.
///
/// Changes show on screen first and are saved after. Saves run one at a time,
/// in the order they were made, so the server always ends up where the user
/// left things. If a save fails, the notice goes back to the last value the
/// server confirmed, unless the user has changed it again since.
@Riverpod(keepAlive: true)
class NoticeBoard extends _$NoticeBoard {
  /// The last read state the server confirmed, by notice id.
  final _confirmed = <String, bool>{};

  /// The newest unsaved change for each notice, by notice id.
  final _pending = <String, int>{};

  /// Notices changed since the current refresh began. Its answer is already
  /// out of date for these.
  final _changedDuringRefresh = <String>{};

  Future<void> _saveQueue = Future.value();
  int _lastChange = 0;

  @override
  Future<NoticeFeed> build() async {
    final feed = await ref.watch(noticeRepositoryProvider).fetchNotices();
    _pending.clear();
    _confirm(feed.notices);
    return feed;
  }

  /// Loads again but keeps the current list on screen. Returns false if it
  /// failed, in which case the list is left alone.
  Future<bool> refresh() async {
    _changedDuringRefresh
      ..clear()
      ..addAll(_pending.keys);
    final NoticeFeed feed;
    try {
      feed = await ref.read(noticeRepositoryProvider).fetchNotices();
    } on NoticeFailure {
      return false;
    }

    final local = {
      for (final notice in state.value?.notices ?? const <Notice>[])
        if (_changedDuringRefresh.contains(notice.id)) notice.id: notice.isRead,
    };
    _confirm(feed.notices.where((notice) => !local.containsKey(notice.id)));
    state = AsyncData(_withReadState(feed, local));
    return true;
  }

  /// Returns false if the change was rolled back. Asking for the state a notice
  /// is already in does nothing, which is what makes double taps harmless.
  Future<bool> setRead(String id, {required bool isRead}) async {
    final notices = state.value?.notices ?? const <Notice>[];
    if (!notices.any((n) => n.id == id && n.isRead != isRead)) return true;
    return _change(
      [id],
      isRead,
      (repository) => repository.setRead(id, isRead: isRead),
    );
  }

  /// Returns false if the change was rolled back.
  Future<bool> markAllRead() async {
    final notices = state.value?.notices ?? const <Notice>[];
    if (notices.every((n) => n.isRead)) return true;
    return _change(
      // Every id, not only the unread ones: this replaces any earlier change
      // that is still waiting to save.
      [for (final notice in notices) notice.id],
      true,
      (repository) => repository.markAllRead(),
    );
  }

  Future<bool> _change(
    List<String> ids,
    bool isRead,
    Future<void> Function(NoticeRepository) save,
  ) {
    final change = ++_lastChange;
    for (final id in ids) {
      _pending[id] = change;
      _changedDuringRefresh.add(id);
    }
    _show({for (final id in ids) id: isRead});

    final result = _saveQueue.then((_) => _save(change, ids, isRead, save));
    _saveQueue = result;
    return result;
  }

  Future<bool> _save(
    int change,
    List<String> ids,
    bool isRead,
    Future<void> Function(NoticeRepository) save,
  ) async {
    var saved = true;
    try {
      await save(ref.read(noticeRepositoryProvider));
    } on NoticeFailure {
      saved = false;
    }
    if (!ref.mounted) return true;

    if (saved) {
      for (final id in ids) {
        _confirmed[id] = isRead;
      }
    }
    // Skip notices the user has changed again: the newer change decides.
    final settled = ids.where((id) => _pending[id] == change).toList();
    settled.forEach(_pending.remove);
    if (saved) return true;

    final rolledBack = {
      for (final id in settled)
        if (_confirmed[id] != isRead) id: _confirmed[id] ?? !isRead,
    };
    _show(rolledBack);
    return rolledBack.isEmpty;
  }

  void _confirm(Iterable<Notice> notices) {
    for (final notice in notices) {
      _confirmed[notice.id] = notice.isRead;
    }
  }

  void _show(Map<String, bool> readState) {
    final feed = state.value;
    if (feed != null) state = AsyncData(_withReadState(feed, readState));
  }

  NoticeFeed _withReadState(NoticeFeed feed, Map<String, bool> readState) =>
      feed.copyWith(
        notices: [
          for (final notice in feed.notices)
            notice.copyWith(isRead: readState[notice.id] ?? notice.isRead),
        ],
      );
}

@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(noticeBoardProvider).value?.notices ?? const [];
  return notices.where((notice) => !notice.isRead).length;
}
