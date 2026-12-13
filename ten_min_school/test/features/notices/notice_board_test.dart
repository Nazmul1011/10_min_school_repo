import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_min_school/features/notices/domain/notice_repository.dart';
import 'package:ten_min_school/features/notices/presentation/notice_board.dart';

import '../../support/fakes.dart';

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = FakeNoticeRepository();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    await container.read(noticeBoardProvider.future);
  });

  NoticeBoard board() => container.read(noticeBoardProvider.notifier);
  int unread() => container.read(unreadCountProvider);
  bool isRead(String id) => container
      .read(noticeBoardProvider)
      .requireValue
      .notices
      .firstWhere((n) => n.id == id)
      .isRead;

  test('marks read before the save finishes', () async {
    repository.saveGates.add(Completer());
    final saved = board().setRead('n_001', isRead: true);
    expect(isRead('n_001'), isTrue);
    expect(unread(), 4);
    repository.saveGates.single.complete();
    expect(await saved, isTrue);
    expect(unread(), 4);
  });

  test('a failed save rolls back', () async {
    repository.failSave = true;
    expect(await board().setRead('n_001', isRead: true), isFalse);
    expect(isRead('n_001'), isFalse);
    expect(unread(), 5);
  });

  test('asking twice sends one request', () async {
    await Future.wait([
      board().setRead('n_001', isRead: true),
      board().setRead('n_001', isRead: true),
    ]);
    await Future.wait([board().markAllRead(), board().markAllRead()]);
    expect(repository.saves, ['n_001:read', 'all']);
  });

  test('a failed mark all only restores what was unread', () async {
    await board().setRead('n_001', isRead: true);
    repository.failSave = true;
    expect(await board().markAllRead(), isFalse);
    expect(unread(), 4);
    expect(isRead('n_001'), isTrue);
    expect(isRead('n_002'), isTrue);
  });

  test('an old failure does not undo a newer mark all', () async {
    final first = Completer<void>();
    repository.saveGates.add(first);
    final single = board().setRead('n_001', isRead: true);
    final all = board().markAllRead();
    await pumpEventQueue();
    first.completeError(const NoticeFailure('late'));
    expect(await single, isTrue);
    expect(await all, isTrue);
    expect(unread(), 0);
  });

  test('mark all failing after a single failure restores both', () async {
    repository.failSave = true;
    final single = board().setRead('n_001', isRead: true);
    final all = board().markAllRead();
    expect(await single, isTrue);
    expect(await all, isFalse);
    expect(unread(), 5);
  });

  test('refresh does not overwrite a change made while it ran', () async {
    final gate = repository.loadGate = Completer();
    final refreshed = board().refresh();
    await board().setRead('n_001', isRead: true);
    gate.complete();
    expect(await refreshed, isTrue);
    expect(isRead('n_001'), isTrue);
  });

  test('a failed refresh keeps the list', () async {
    repository.failLoad = true;
    expect(await board().refresh(), isFalse);
    expect(
      container.read(noticeBoardProvider).requireValue.notices,
      hasLength(12),
    );
  });
}
