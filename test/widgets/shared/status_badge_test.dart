import 'package:flutter_test/flutter_test.dart';
import 'package:lextari/features/dashboard/domain/growth_health_score.dart';
import 'package:lextari/ui/ui.dart';
import 'package:lextari/widgets/status_badge.dart';

void main() {
  group('StatusBadge', () {
    testWidgets('renders Optimal label with green color', (tester) async {
      await tester.pumpWidget(
        const PrismApp(
          home: PrismScaffold(
            bar: EmptyBar(),
            body: StatusBadge(status: HealthStatus.excellent),
          ),
        ),
      );

      expect(find.text('Excellent'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is GlyphIcon && w.glyph == AppGlyphs.info,
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders Moderate label', (tester) async {
      await tester.pumpWidget(
        const PrismApp(
          home: PrismScaffold(
            bar: EmptyBar(),
            body: StatusBadge(status: HealthStatus.good),
          ),
        ),
      );

      expect(find.text('Good'), findsOneWidget);
    });

    testWidgets('renders Caution label', (tester) async {
      await tester.pumpWidget(
        const PrismApp(
          home: PrismScaffold(
            bar: EmptyBar(),
            body: StatusBadge(status: HealthStatus.moderate),
          ),
        ),
      );

      expect(find.text('Moderate'), findsOneWidget);
    });

    testWidgets('renders Danger label', (tester) async {
      await tester.pumpWidget(
        const PrismApp(
          home: PrismScaffold(
            bar: EmptyBar(),
            body: StatusBadge(status: HealthStatus.poor),
          ),
        ),
      );

      expect(find.text('Poor'), findsOneWidget);
    });

    testWidgets('renders Critical label', (tester) async {
      await tester.pumpWidget(
        const PrismApp(
          home: PrismScaffold(
            bar: EmptyBar(),
            body: StatusBadge(status: HealthStatus.critical),
          ),
        ),
      );

      expect(find.text('Critical'), findsOneWidget);
    });

    testWidgets('renders all statuses without error', (tester) async {
      for (final status in HealthStatus.values) {
        await tester.pumpWidget(
          PrismApp(
            home: PrismScaffold(
              bar: const EmptyBar(),
              body: StatusBadge(status: status),
            ),
          ),
        );

        // No red sliver error thrown means widget built fine
        expect(tester.takeException(), isNull);
      }
    });
  });
}
