import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

@freezed
abstract class NoticeFeedDto with _$NoticeFeedDto {
  const factory NoticeFeedDto({
    required String serverTime,
    required List<NoticeDto> notices,
  }) = _NoticeFeedDto;

  const NoticeFeedDto._();

  factory NoticeFeedDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeFeedDtoFromJson(json);

  NoticeFeed toDomain() {
    final now = _parseSchoolTime(serverTime);
    return NoticeFeed(
      serverTime: now,
      notices: [for (final notice in notices) notice.toDomain(now)]
        ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt)),
    );
  }
}

@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    @JsonKey(unknownEnumValue: NoticeCategory.general)
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  const NoticeDto._();

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain(DateTime serverTime) => Notice(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: parsePublishedAt(publishedAt, serverTime),
    isRead: isRead,
    link: link == null ? null : Uri.tryParse(link!),
  );
}

/// The brief's data has times without a date ("09:45:00"). Those mean the most
/// recent moment with that time: today, or yesterday if it is still ahead of
/// [serverTime]. Full timestamps are used as they are.
DateTime parsePublishedAt(String value, DateTime serverTime) {
  if (value.contains('T')) return _parseSchoolTime(value);
  final today = serverTime.toIso8601String().split('T').first;
  final time = _parseSchoolTime('${today}T$value');
  return time.isAfter(serverTime)
      ? time.subtract(const Duration(days: 1))
      : time;
}

/// The API sends school wall-clock time with no zone. Reading it all as UTC
/// keeps the maths away from the phone's own zone and daylight saving.
DateTime _parseSchoolTime(String value) => DateTime.parse('${value}Z');
