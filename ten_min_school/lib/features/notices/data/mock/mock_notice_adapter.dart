import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../read_flag_store.dart';

/// Stands in for the server. Dio sends real requests and this answers them, so
/// moving to a real API means deleting this class and setting a base URL.
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required ReadFlagStore store,
    required Future<String> Function() loadSeed,
    required Future<bool> Function() isOnline,
    required bool Function() takeLoadFault,
    required bool Function() takeSaveFault,
    Duration loadDelay = const Duration(seconds: 5),
    Duration saveDelay = const Duration(milliseconds: 500),
  }) : _store = store,
       _loadSeed = loadSeed,
       _isOnline = isOnline,
       _takeLoadFault = takeLoadFault,
       _takeSaveFault = takeSaveFault,
       _loadDelay = loadDelay,
       _saveDelay = saveDelay;

  final ReadFlagStore _store;
  final Future<String> Function() _loadSeed;
  final Future<bool> Function() _isOnline;

  /// Each returns true once after the debug switch is turned on.
  final bool Function() _takeLoadFault;
  final bool Function() _takeSaveFault;

  final Duration _loadDelay;
  final Duration _saveDelay;

  Map<String, dynamic>? _seed;
  late final Map<String, bool> _readFlags;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await _requireNetwork(options);
    await _loadSeedOnce();

    final isLoad = options.method == 'GET';
    if (isLoad ? _takeLoadFault() : _takeSaveFault()) {
      await Future<void>.delayed(_saveDelay);
      return _json(500, {'error': 'debug_fault'});
    }

    await Future<void>.delayed(isLoad ? _loadDelay : _saveDelay);
    // Checked again because the connection can drop while we wait.
    await _requireNetwork(options);

    final path = options.uri.pathSegments;
    return switch ((options.method, path)) {
      ('GET', ['notices']) => _getNotices(
        unreadOnly: options.queryParameters['filter'] == 'unread',
      ),
      ('POST', ['notices', 'read-all']) => _markAllRead(),
      ('POST', ['notices', final id, 'read']) => _setRead(id, true),
      ('POST', ['notices', final id, 'unread']) => _setRead(id, false),
      _ => _json(404, {'error': 'not_found'}),
    };
  }

  ResponseBody _getNotices({required bool unreadOnly}) => _json(200, {
    'server_time': _seed!['server_time'],
    'notices': [
      // EMPTY STATE: comment out the next line and hot restart to see it.
      ..._notices(unreadOnly: unreadOnly),
    ],
  });

  Iterable<Map<String, dynamic>> _notices({required bool unreadOnly}) =>
      (_seed!['notices'] as List)
          .cast<Map<String, dynamic>>()
          .map((notice) => {...notice, 'is_read': _readFlags[notice['id']]})
          .where((notice) => !unreadOnly || notice['is_read'] == false);

  Future<ResponseBody> _setRead(String id, bool isRead) async {
    if (!_readFlags.containsKey(id)) {
      return _json(404, {'error': 'not_found'});
    }
    _readFlags[id] = isRead;
    await _store.save(_readFlags);
    return _json(200, {'id': id, 'is_read': isRead});
  }

  Future<ResponseBody> _markAllRead() async {
    final updated = _readFlags.values.where((isRead) => !isRead).length;
    _readFlags.updateAll((_, _) => true);
    await _store.save(_readFlags);
    return _json(200, {'updated': updated});
  }

  /// Starts from the JSON file, then lays the saved flags on top.
  Future<void> _loadSeedOnce() async {
    if (_seed != null) return;
    final seed = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    if (_seed != null) return;
    final saved = _store.load();
    _readFlags = {
      for (final notice in (seed['notices'] as List).cast<Map>())
        notice['id'] as String:
            saved[notice['id']] ?? notice['is_read'] as bool,
    };
    _seed = seed;
  }

  Future<void> _requireNetwork(RequestOptions options) async {
    if (await _isOnline()) return;
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'The phone is offline',
    );
  }

  ResponseBody _json(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
