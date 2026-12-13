import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/debug/fault_switch.dart';
import 'core/storage/preferences.dart';
import 'features/notices/data/mock/mock_notice_adapter.dart';
import 'features/notices/data/notice_repository_impl.dart';
import 'features/notices/data/read_flag_store.dart';
import 'features/notices/domain/notice_repository.dart';
import 'features/notices/presentation/notice_board.dart';

/// Starts the app and connects the layers. This is the only place that knows
/// both the screens and the data layer.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final preferences = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      useOnlyLangCode: true,
      child: ProviderScope(
        // Riverpod retries failed providers by itself. Here the user decides,
        // with the Retry button.
        retry: (_, _) => null,
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          noticeRepositoryProvider.overrideWith(_createNoticeRepository),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
}

NoticeRepository _createNoticeRepository(Ref ref) {
  final faults = ref.read(faultSwitchProvider.notifier);
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.invalid'))
    ..httpClientAdapter = MockNoticeAdapter(
      store: ReadFlagStore(ref.read(preferencesProvider)),
      loadSeed: () => rootBundle.loadString('assets/mock/notices.json'),
      isOnline: () async => !(await Connectivity().checkConnectivity())
          .contains(ConnectivityResult.none),
      takeLoadFault: () => faults.take(Fault.load),
      takeSaveFault: () => faults.take(Fault.save),
    );
  return NoticeRepositoryImpl(dio);
}
