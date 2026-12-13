import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/notices/presentation/notice_board_screen.dart';

part 'app_router.g.dart';

/// One route for now. Notices open in place, so there is no detail route.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const NoticeBoardScreen())],
  );
  ref.onDispose(router.dispose);
  return router;
}
