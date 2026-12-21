import 'package:flutter_test/flutter_test.dart';
import 'package:lextari/features/dashboard/domain/growth_health_score.dart';
import 'package:lextari/features/dashboard/domain/sensor_key.dart';
import 'package:lextari/features/dashboard/domain/sensor_reading.dart';

SensorReading _reading(SensorKey key, double value) => SensorReading(
  value: value,
  unit: key == SensorKey.temperature ? '°C' : '%',
  recordedAt: DateTime(2026, 12, 20),
);

void main() {
  const defaultConfig = HealthConfig();

  group('GrowthHealthScore.compute', () {
    test('returns 100 and excellent when all readings are in ideal range', () {
      final readings = {
        SensorKey.soilMoisture: _reading(SensorKey.soilMoisture, 45),
        SensorKey.temperature: _reading(SensorKey.temperature, 26),
        SensorKey.humidity: _reading(SensorKey.humidity, 65),
      };

      final result = GrowthHealthScore.compute(readings, defaultConfig);

      expect(result.score, 100.0);
      expect(result.status, HealthStatus.excellent);
      expect(result.isOptimal, isTrue);
      expect(result.componentScores[SensorKey.soilMoisture], 1.0);
      expect(result.componentScores[SensorKey.temperature], 1.0);
      expect(result.componentScores[SensorKey.humidity], 1.0);
    });

    test('matches worked example T=28, H=55, S=25 -> 79.0 (good)', () {
      final readings = {
        SensorKey.temperature: _reading(SensorKey.temperature, 28),
        SensorKey.humidity: _reading(SensorKey.humidity, 55),
        SensorKey.soilMoisture: _reading(SensorKey.soilMoisture, 25),
      };

      final result = GrowthHealthScore.compute(readings, defaultConfig);

      expect(result.score, 79.0);
      expect(result.status, HealthStatus.good);
      expect(result.componentScores[SensorKey.temperature], 1.0);
      expect(result.componentScores[SensorKey.humidity], 0.8);
      expect(result.componentScores[SensorKey.soilMoisture], 0.7);
    });

    test('returns moderate when soil is very dry (15%)', () {
      final readings = {
        SensorKey.soilMoisture: _reading(SensorKey.soilMoisture, 15),
        SensorKey.temperature: _reading(SensorKey.temperature, 24),
        SensorKey.humidity: _reading(SensorKey.humidity, 65),
      };

      final result = GrowthHealthScore.compute(readings, defaultConfig);

      expect(result.score, closeTo(65.0, 1e-9));
      expect(result.status, HealthStatus.moderate);
    });

    test('returns poor when soil and humidity are critically low', () {
      final readings = {
        SensorKey.soilMoisture: _reading(SensorKey.soilMoisture, 5),
        SensorKey.temperature: _reading(SensorKey.temperature, 25),
        SensorKey.humidity: _reading(SensorKey.humidity, 25),
      };

      final result = GrowthHealthScore.compute(readings, defaultConfig);

      expect(result.score, 20.0);
      expect(result.status, HealthStatus.critical);
      expect(result.isCritical, isTrue);
      expect(result.isDanger, isTrue);
    });

    test('returns 0 and critical when readings map is empty', () {
      final result = GrowthHealthScore.compute({}, defaultConfig);

      expect(result.score, 0.0);
      expect(result.status, HealthStatus.critical);
    });
  });
}
