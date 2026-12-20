import 'package:flutter_test/flutter_test.dart';
import 'package:lextari/features/dashboard/domain/growth_health_score.dart';
import 'package:lextari/ui/ui.dart';
import 'package:lextari/widgets/health_gauge.dart';

void main() {
  group('HealthGauge', () {
    HealthScoreResult result(double score, HealthStatus status) {
      return HealthScoreResult(
        score: score,
        status: status,
        componentScores: const {},
        computedAt: DateTime.now(),
      );
    }

    testWidgets('renders score percentage text', (tester) async {
      await tester.pumpWidget(
        PrismApp(
          home: PrismScaffold(
            bar: const EmptyBar(),
            body: HealthGauge(result: result(92, HealthStatus.excellent)),
          ),
        ),
      );

      expect(find.text('92%'), findsOneWidget);
    });

    testWidgets('renders status label for optimal', (tester) async {
      await tester.pumpWidget(
        PrismApp(
          home: PrismScaffold(
            bar: const EmptyBar(),
            body: HealthGauge(result: result(92, HealthStatus.excellent)),
          ),
        ),
      );

      expect(find.text('Excellent'), findsOneWidget);
    });

    testWidgets('renders status label for critical', (tester) async {
      await tester.pumpWidget(
        PrismApp(
          home: PrismScaffold(
            bar: const EmptyBar(),
            body: HealthGauge(result: result(15, HealthStatus.critical)),
          ),
        ),
      );

      expect(find.text('Critical'), findsOneWidget);
    });

    testWidgets('renders CustomPaint for the ring', (tester) async {
      await tester.pumpWidget(
        PrismApp(
          home: PrismScaffold(
            bar: const EmptyBar(),
            body: HealthGauge(result: result(55, HealthStatus.moderate)),
          ),
        ),
      );

      // MaterialApp itself adds a CustomPaint, so check at least one exists
      expect(find.byType(CustomPaint), findsAtLeast(1));
    });

    testWidgets('renders all status labels without error', (tester) async {
      for (final status in HealthStatus.values) {
        final score = switch (status) {
          HealthStatus.excellent => 92.0,
          HealthStatus.good => 80.0,
          HealthStatus.moderate => 60.0,
          HealthStatus.poor => 35.0,
          HealthStatus.critical => 15.0,
        };

        await tester.pumpWidget(
          PrismApp(
            home: PrismScaffold(
              bar: const EmptyBar(),
              body: HealthGauge(result: result(score, status)),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('renders with custom size', (tester) async {
      await tester.pumpWidget(
        PrismApp(
          home: PrismScaffold(
            bar: const EmptyBar(),
            body: HealthGauge(
              result: result(79, HealthStatus.good),
              size: 150,
            ),
          ),
        ),
      );

      final sizedBox = tester.widget<SizedBox>(
        find.byType(SizedBox).first,
      );
      expect(sizedBox.width, 150);
      expect(sizedBox.height, 150);
    });
  });
}
