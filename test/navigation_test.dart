import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/layout/sidebar.dart';
import 'package:portfolio/home.dart';

void main() {
  Future<double> scrollOffset(WidgetTester tester) async {
    final scrollable = find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(Scrollable),
    );
    final state = tester.state<ScrollableState>(scrollable.first);
    return state.position.pixels;
  }

  testWidgets('sidebar navigation scrolls to a section', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HomePage());
    await tester.pump(const Duration(milliseconds: 800));

    expect(await scrollOffset(tester), 0);

    await tester.tap(
      find.descendant(
        of: find.byType(Sidebar),
        matching: find.text('Projects'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(await scrollOffset(tester), greaterThan(0));
  });

  testWidgets('hero "View Projects" button scrolls down', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HomePage());
    await tester.pump(const Duration(milliseconds: 800));

    expect(await scrollOffset(tester), 0);

    await tester.tap(find.text('View Projects'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(await scrollOffset(tester), greaterThan(0));
  });

  testWidgets('mobile top nav scrolls to a section', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HomePage());
    await tester.pump(const Duration(milliseconds: 800));

    expect(await scrollOffset(tester), 0);

    // The mobile nav is built before the page content, so the first match is
    // the nav item.
    await tester.tap(find.text('About').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(await scrollOffset(tester), greaterThan(0));
  });

  for (final size in const [
    Size(390, 844), // phone
    Size(768, 1024), // tablet
    Size(1280, 800), // laptop
    Size(1920, 1080), // desktop
  ]) {
    testWidgets('renders without overflow at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const HomePage());
      await tester.pump(const Duration(milliseconds: 800));

      expect(tester.takeException(), isNull);
    });
  }
}
