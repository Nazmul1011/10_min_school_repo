// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_board.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The data layer is plugged in from bootstrap, so nothing here imports it.

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

/// The data layer is plugged in from bootstrap, so nothing here imports it.

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  /// The data layer is plugged in from bootstrap, so nothing here imports it.
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'26aaad2f3a5fbc673003b3b2a0a9c37ac37e1714';

/// Holds the notices and every change to their read state.
///
/// Changes show on screen first and are saved after. Saves run one at a time,
/// in the order they were made, so the server always ends up where the user
/// left things. If a save fails, the notice goes back to the last value the
/// server confirmed, unless the user has changed it again since.

@ProviderFor(NoticeBoard)
final noticeBoardProvider = NoticeBoardProvider._();

/// Holds the notices and every change to their read state.
///
/// Changes show on screen first and are saved after. Saves run one at a time,
/// in the order they were made, so the server always ends up where the user
/// left things. If a save fails, the notice goes back to the last value the
/// server confirmed, unless the user has changed it again since.
final class NoticeBoardProvider
    extends $AsyncNotifierProvider<NoticeBoard, NoticeFeed> {
  /// Holds the notices and every change to their read state.
  ///
  /// Changes show on screen first and are saved after. Saves run one at a time,
  /// in the order they were made, so the server always ends up where the user
  /// left things. If a save fails, the notice goes back to the last value the
  /// server confirmed, unless the user has changed it again since.
  NoticeBoardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeBoardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeBoardHash();

  @$internal
  @override
  NoticeBoard create() => NoticeBoard();
}

String _$noticeBoardHash() => r'3b2d5e25e100158889ce0e9605fa1407b584a95f';

/// Holds the notices and every change to their read state.
///
/// Changes show on screen first and are saved after. Saves run one at a time,
/// in the order they were made, so the server always ends up where the user
/// left things. If a save fails, the notice goes back to the last value the
/// server confirmed, unless the user has changed it again since.

abstract class _$NoticeBoard extends $AsyncNotifier<NoticeFeed> {
  FutureOr<NoticeFeed> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticeFeed>, NoticeFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeFeed>, NoticeFeed>,
              AsyncValue<NoticeFeed>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'5d697f47af9f153766c22f625b8576dd53d346d1';
