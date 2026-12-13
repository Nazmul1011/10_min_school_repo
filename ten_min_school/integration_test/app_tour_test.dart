import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_min_school/bootstrap.dart';
import 'package:ten_min_school/features/notices/presentation/widgets/notice_skeleton.dart';

/// Walks through the real app, mock delays included. tool/capture.sh watches
/// for the TOUR lines and takes the screenshots and the recording.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('tour', (tester) async {
    Future<void> wait(int milliseconds) =>
        tester.pump(Duration(milliseconds: milliseconds));

    Future<void> shot(String name) async {
      debugPrint('TOUR shot $name');
      await wait(1500);
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
        await wait(100);
      }
      expect(finder, findsWidgets);
    }

    Future<void> tap(Finder finder, {int then = 700}) async {
      await tester.tap(finder.first);
      await wait(then);
    }

    Future<void> closeSheet() async {
      await tester.tapAt(const Offset(200, 80));
      await wait(700);
    }

    final settings = find.byIcon(Icons.filter_alt_outlined);
    Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

    await (await SharedPreferences.getInstance()).clear();
    debugPrint('TOUR record start');
    await wait(1500);

    final loading = Stopwatch()..start();
    await bootstrap();
    await waitFor(find.byType(NoticeSkeleton));
    await shot('01_loading');
    await waitFor(find.text('Exam reminder'));
    expect(loading.elapsed, greaterThan(const Duration(seconds: 5)));
    await shot('02_notices');

    await tap(find.text('Exam reminder'));
    await shot('03_notice_opened');

    await tap(settings);
    await tap(find.text('Fail the next save'));
    await shot('04_settings');
    await closeSheet();
    await tap(find.text('Class rescheduled'));
    await waitFor(find.text("Couldn't mark as read"));
    await wait(400);
    await shot('05_save_failed');
    await tap(find.text('Retry'), then: 1200);

    await tap(chip('Unread'), then: 1200);
    await shot('06_unread_filter');
    await tap(find.text('Mark all read'), then: 1000);
    await shot('07_all_caught_up');
    await tap(chip('All'), then: 1200);
    debugPrint('TOUR record stop');
    await wait(1000);

    await tap(settings);
    await tap(find.text('Fail the next load'));
    await tap(find.text('Reload from the start'));
    await waitFor(find.text("Couldn't load notices"));
    await wait(500);
    await shot('08_error');
    await tap(find.text('Retry'));
    expect(find.byType(NoticeSkeleton), findsOneWidget);
    await waitFor(find.text('Exam reminder'));

    await tester.drag(find.text('Exam reminder'), const Offset(400, 0));
    await wait(1000);
    await shot('09_swipe_undo');
    await wait(6000);

    await tap(settings);
    await tap(find.text('বাংলা'));
    await closeSheet();
    await tap(find.text('পরীক্ষার রুটিন প্রকাশিত'));
    await shot('10_bangla');
    await tap(settings);
    await tap(find.text('ডার্ক'));
    await closeSheet();
    await shot('11_dark_bangla');

    final context = tester.element(settings);
    if (context.mounted) await context.setLocale(const Locale('en'));
    await wait(700);
    await shot('12_dark');
    await (await SharedPreferences.getInstance()).clear();
    debugPrint('TOUR end');
  }, timeout: const Timeout(Duration(minutes: 4)));
}
