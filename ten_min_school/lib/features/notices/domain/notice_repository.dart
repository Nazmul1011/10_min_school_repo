import 'notice.dart';

/// What the screens need from the data layer. Every method throws
/// [NoticeFailure] when the request doesn't go through.
abstract interface class NoticeRepository {
  Future<NoticeFeed> fetchNotices();

  Future<void> setRead(String id, {required bool isRead});

  Future<void> markAllRead();
}

/// The only error the presentation layer sees. The cause is for logs, never for
/// the user.
class NoticeFailure implements Exception {
  const NoticeFailure(this.cause);

  final Object cause;

  @override
  String toString() => 'NoticeFailure($cause)';
}
