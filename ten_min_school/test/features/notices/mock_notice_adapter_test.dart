import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_min_school/features/notices/data/mock/mock_notice_adapter.dart';
import 'package:ten_min_school/features/notices/data/notice_dto.dart';
import 'package:ten_min_school/features/notices/data/notice_repository_impl.dart';
import 'package:ten_min_school/features/notices/data/read_flag_store.dart';
import 'package:ten_min_school/features/notices/domain/notice_repository.dart';

import '../../support/fakes.dart';

void main() {
  var online = true;
  var loadFault = false;
  var saveFault = false;

  bool takeLoad() {
    final armed = loadFault;
    loadFault = false;
    return armed;
  }

  bool takeSave() {
    final armed = saveFault;
    saveFault = false;
    return armed;
  }

  /// A fresh adapter over the same storage is what an app restart looks like.
  Future<Dio> startApp() async =>
      Dio(BaseOptions(baseUrl: 'https://mock.invalid'))
        ..httpClientAdapter = MockNoticeAdapter(
          store: ReadFlagStore(await SharedPreferences.getInstance()),
          loadSeed: () async => readSeed(),
          isOnline: () async => online,
          takeLoadFault: takeLoad,
          takeSaveFault: takeSave,
          loadDelay: Duration.zero,
          saveDelay: Duration.zero,
        );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    online = true;
    loadFault = saveFault = false;
  });

  test('GET /notices returns all 12, newest first once mapped', () async {
    final feed = await NoticeRepositoryImpl(await startApp()).fetchNotices();
    expect(feed.notices, hasLength(12));
    expect(feed.notices.first.id, 'n_005');
    expect(feed.notices.last.id, 'n_012');
  });

  test('GET /notices?filter=unread returns only unread notices', () async {
    final response = await (await startApp()).get<Map<String, dynamic>>(
      '/notices',
      queryParameters: {'filter': 'unread'},
    );
    final notices = response.data!['notices'] as List;
    expect(notices, hasLength(5));
    expect(notices.every((n) => (n as Map)['is_read'] == false), isTrue);
  });

  test('POST answers have the shapes in the brief', () async {
    final dio = await startApp();
    final one = await dio.post<dynamic>('/notices/n_001/read');
    expect(one.data, {'id': 'n_001', 'is_read': true});
    final all = await dio.post<dynamic>('/notices/read-all');
    expect(all.data, {'updated': 4});
  });

  test('read state survives a restart', () async {
    await NoticeRepositoryImpl(await startApp()).setRead('n_001', isRead: true);
    final feed = await NoticeRepositoryImpl(await startApp()).fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('a save fault fails once and stores nothing', () async {
    saveFault = true;
    final repository = NoticeRepositoryImpl(await startApp());
    await expectLater(
      repository.setRead('n_001', isRead: true),
      throwsA(isA<NoticeFailure>()),
    );
    final feed = await NoticeRepositoryImpl(await startApp()).fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
    await repository.setRead('n_001', isRead: true);
  });

  test('loading fails offline and works again after reconnecting', () async {
    final repository = NoticeRepositoryImpl(await startApp());
    online = false;
    await expectLater(repository.fetchNotices(), throwsA(isA<NoticeFailure>()));
    online = true;
    expect((await repository.fetchNotices()).notices, hasLength(12));
  });

  test('a time with no date is the latest one not in the future', () {
    final now = DateTime.utc(2026, 12, 13, 12);
    expect(
      parsePublishedAt('11:59:59', now),
      DateTime.utc(2026, 12, 13, 11, 59, 59),
    );
    expect(parsePublishedAt('12:00:00', now), now);
    expect(
      parsePublishedAt('16:00:01', now),
      DateTime.utc(2026, 12, 12, 16, 0, 1),
    );
  });
}
