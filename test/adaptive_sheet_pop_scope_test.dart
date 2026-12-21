import 'dart:async';

import 'package:adaptive_smooth_sheets/adaptive_smooth_sheets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, size) in [('bottom sheet', const Size(400, 800)), ('dialog', const Size(900, 800))]) {
    group(name, () {
      late _GuardedPageState page;
      late NavigatorState rootNavigator;

      Future<void> openGuardedPage(WidgetTester tester, {required bool lookUpWithOwnContext}) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_app(_GuardedPage(lookUpWithOwnContext: lookUpWithOwnContext)));
        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        page = tester.state<_GuardedPageState>(find.byType(_GuardedPage));
        rootNavigator = Navigator.of(tester.element(find.text('Open')), rootNavigator: true);
      }

      testWidgets('stops rebuilding a page that looked the navigator up with its own context', (tester) async {
        await openGuardedPage(tester, lookUpWithOwnContext: true);

        await tester.tap(find.text('Continue'));
        await tester.pump();
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(find.text('Second page'), findsOneWidget);

        final buildsBefore = page.builds;
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        expect(page.builds, buildsBefore, reason: 'an unchanged pop scope must not notify the sheet navigator');
        expect(tester.binding.hasScheduledFrame, isFalse);
      });

      testWidgets('settles after continuing', (tester) async {
        await openGuardedPage(tester, lookUpWithOwnContext: true);

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Second page'), findsOneWidget);
      });

      testWidgets('keeps a page that looked the navigator up below the scope settled', (tester) async {
        await openGuardedPage(tester, lookUpWithOwnContext: false);

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Second page'), findsOneWidget);
      });

      testWidgets('still applies a changed canPop', (tester) async {
        await openGuardedPage(tester, lookUpWithOwnContext: true);

        await rootNavigator.maybePop();
        await tester.pump();
        expect(page.blockedAttempts, 1, reason: 'closing is blocked and reported');
        expect(find.byType(_GuardedPage), findsOneWidget);

        page.update(() => page.canPop = true);
        await tester.pump();
        await tester.pump();
        await rootNavigator.maybePop();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.byType(_GuardedPage), findsNothing, reason: 'closing is allowed once canPop is true');
      });

      testWidgets('still applies a callback that appears or disappears', (tester) async {
        await openGuardedPage(tester, lookUpWithOwnContext: true);

        page.update(() => page.withCallback = false);
        await tester.pump();
        await tester.pump();
        await rootNavigator.maybePop();
        await tester.pump();
        expect(page.blockedAttempts, 0, reason: 'without a callback nothing is reported');

        page.update(() => page.withCallback = true);
        await tester.pump();
        await tester.pump();
        await rootNavigator.maybePop();
        await tester.pump();
        expect(page.blockedAttempts, 1, reason: 'the new callback receives the blocked attempt');
      });
    });
  }
}

Widget _app(Widget page) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () => unawaited(
              showAdaptiveSheet<void>(
                context: context,
                page: AdaptiveSheetPage<void>(child: page),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
}

/// A guarded page like one step of a multi-step form: it builds the pop scope and continues to a second page.
///
/// With [lookUpWithOwnContext] the continue handler looks the navigator up with the context of the widget that builds
/// the pop scope, which subscribes that widget to the navigator's updates.
class _GuardedPage extends StatefulWidget {
  const _GuardedPage({required this.lookUpWithOwnContext});

  final bool lookUpWithOwnContext;

  @override
  State<_GuardedPage> createState() => _GuardedPageState();
}

class _GuardedPageState extends State<_GuardedPage> {
  int builds = 0;
  int blockedAttempts = 0;
  bool canPop = false;
  bool withCallback = true;

  void update(VoidCallback change) => setState(change);

  @override
  Widget build(BuildContext context) {
    builds++;
    return AdaptiveSheetPopScope<void>(
      canPop: canPop,
      // A new closure on every build, as most callers pass one.
      onPopInvokedWithResult: withCallback
          ? (didPop, result) {
              if (!didPop) blockedAttempts++;
            }
          : null,
      child: Builder(
        builder: (belowScope) => SizedBox(
          height: 200,
          child: Center(
            child: FilledButton(
              onPressed: () {
                final lookupContext = widget.lookUpWithOwnContext ? context : belowScope;
                unawaited(
                  AdaptiveSheetNavigator.of(lookupContext).push<void>(
                    const AdaptiveSheetPage<void>(
                      child: SizedBox(height: 200, child: Center(child: Text('Second page'))),
                    ),
                  ),
                );
              },
              child: const Text('Continue'),
            ),
          ),
        ),
      ),
    );
  }
}
