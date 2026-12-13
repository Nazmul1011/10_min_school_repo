import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'notice_dto.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  const NoticeRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<NoticeFeed> fetchNotices() => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>('/notices');
    return NoticeFeedDto.fromJson(response.data!).toDomain();
  });

  @override
  Future<void> setRead(String id, {required bool isRead}) => _guard(
    () => _dio.post<void>('/notices/$id/${isRead ? 'read' : 'unread'}'),
  );

  @override
  Future<void> markAllRead() =>
      _guard(() => _dio.post<void>('/notices/read-all'));

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on Object catch (error, stackTrace) {
      // Malformed JSON surfaces as a TypeError, so this catches more than
      // DioException on purpose.
      Error.throwWithStackTrace(NoticeFailure(error), stackTrace);
    }
  }
}
