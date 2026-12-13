import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_min_school/app.dart';
import 'package:ten_min_school/core/storage/preferences.dart';
import 'package:ten_min_school/features/notices/data/notice_dto.dart';
import 'package:ten_min_school/features/notices/domain/notice.dart';
import 'package:ten_min_school/features/notices/domain/notice_repository.dart';
import 'package:ten_min_school/features/notices/presentation/notice_board.dart';

String readSeed() => File('assets/mock/notices.json').readAsStringSync();

NoticeFeed seedFeed() => NoticeFeedDto.fromJson(
  jsonDecode(readSeed()) as Map<String, dynamic>,
).toDomain();

/// Answers at once unless [loadGate] or a [saveGates] entry holds it back.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository([NoticeFeed? feed]) : feed = feed ?? seedFeed();

  NoticeFeed feed;
  bool failLoad = false;
  bool failSave = false;
  Completer<void>? loadGate;

  /// Save n waits for gate n, and fails if the gate completes with an error.
  final saveGates = <Completer<void>>[];
  final saves = <String>[];

  @override
  Future<NoticeFeed> fetchNotices() async {
    final answer = feed;
    final fails = failLoad;
    await loadGate?.future;
    if (fails) throw const NoticeFailure('load');
    return answer;
  }

  @override
  Future<void> setRead(String id, {required bool isRead}) =>
      _save('$id:${isRead ? 'read' : 'unread'}');

  @override
  Future<void> markAllRead() => _save('all');

  Future<void> _save(String call) async {
    saves.add(call);
    final fails = failSave;
    if (saves.length <= saveGates.length) {
      await saveGates[saves.length - 1].future;
    }
    if (fails) throw const NoticeFailure('save');
  }
}

class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync())
          as Map<String, dynamic>;
}

Future<void> pumpApp(
  WidgetTester tester,
  NoticeRepository repository, {
  Locale locale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      assetLoader: const _FileAssetLoader(),
      startLocale: locale,
      useOnlyLangCode: true,
      child: ProviderScope(
        retry: (_, _) => null,
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          noticeRepositoryProvider.overrideWithValue(repository),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}
