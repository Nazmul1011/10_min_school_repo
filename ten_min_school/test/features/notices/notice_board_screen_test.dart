import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_min_school/features/notices/presentation/widgets/notice_card.dart';
import 'package:ten_min_school/features/notices/presentation/widgets/notice_skeleton.dart';

import '../../support/fakes.dart';

const _title = 'Exam reminder';
const _body =
    'Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.';

Finder _cardShowsNew(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(NoticeCard)),
  matching: find.text('New'),
);

Finder _chip(String label) => find.widgetWithText(ChoiceChip, label);

void main() {
  late FakeNoticeRepository repository;
  setUp(() => repository = FakeNoticeRepository());

  testWidgets('shows skeletons, then the list', (tester) async {
    final gate = repository.loadGate = Completer();
    await pumpApp(tester, repository);
    expect(find.byType(NoticeSkeleton), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(NoticeSkeleton), findsNothing);
    expect(find.text(_title), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('shows the empty state', (tester) async {
    repository.feed = repository.feed.copyWith(notices: []);
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('shows the error state, and Retry recovers', (tester) async {
    repository.failLoad = true;
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load notices"), findsOneWidget);

    repository.failLoad = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('tapping opens in place and marks read', (tester) async {
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    expect(_cardShowsNew(_title), findsOneWidget);

    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text(_body), findsOneWidget);
    expect(_cardShowsNew(_title), findsNothing);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('a double tap opens once and saves once', (tester) async {
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_title));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text(_body), findsOneWidget);
    expect(repository.saves, ['n_003:read']);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text(_body), findsNothing);
  });

  testWidgets('a failed save rolls back, and Retry saves it', (tester) async {
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    repository.failSave = true;
    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(_cardShowsNew(_title), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    repository.failSave = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(_cardShowsNew(_title), findsNothing);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('Unread keeps the open notice until it is closed', (
    tester,
  ) async {
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    await tester.tap(_chip('Unread'));
    await tester.pumpAndSettle();
    expect(find.byType(NoticeCard), findsNWidgets(5));

    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text(_body), findsOneWidget);

    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('swiping marks read, and Undo puts it back', (tester) async {
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    await tester.drag(find.text(_title), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(_cardShowsNew(_title), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(_cardShowsNew(_title), findsOneWidget);
    expect(repository.saves, ['n_003:read', 'n_003:unread']);
  });

  testWidgets('pull to refresh loads again', (tester) async {
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();
    repository.failLoad = true;
    await tester.fling(find.text(_title), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't refresh notices"), findsOneWidget);
    expect(find.text(_title), findsOneWidget);
  });

  for (final language in ['en', 'bn']) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // Any overflow fails the test.
      await pumpApp(tester, repository, locale: Locale(language));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();
      expect(find.byType(SegmentedButton<String>), findsOneWidget);
    });
  }

  testWidgets('Bangla shows Bangla text and digits', (tester) async {
    await pumpApp(tester, repository, locale: const Locale('bn'));
    await tester.pumpAndSettle();
    expect(find.text('পরীক্ষার অনুস্মারক'), findsOneWidget);
    expect(find.textContaining('৩ ঘণ্টা আগে'), findsOneWidget);
    expect(find.text('৫'), findsOneWidget);
  });
}
