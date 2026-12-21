import 'package:lextari/features/dashboard/domain/sensor_key.dart';
import 'package:lextari/features/dashboard/domain/sensor_reading.dart';

/// Threshold ranges for Growth Health Score computation.
/// Defaults are for tropical indoor plants.
class HealthConfig {
  /// Creates a [HealthConfig] with per-sensor min/max ranges.
  const HealthConfig({
    this.soilMoistureMin = 30,
    this.soilMoistureMax = 60,
    this.temperatureMin = 20,
    this.temperatureMax = 30,
    this.humidityMin = 60,
    this.humidityMax = 70,
  });

  /// Minimum acceptable soil moisture percentage.
  final double soilMoistureMin;

  /// Maximum acceptable soil moisture percentage.
  final double soilMoistureMax;

  /// Minimum acceptable temperature in Celsius.
  final double temperatureMin;

  /// Maximum acceptable temperature in Celsius.
  final double temperatureMax;

  /// Minimum acceptable humidity percentage.
  final double humidityMin;

  /// Maximum acceptable humidity percentage.
  final double humidityMax;
}

/// Categorised health level used throughout the UI for colour-coding.
enum HealthStatus {
  /// Plant health is in the best possible range (90–100%).
  excellent,

  /// Plant health is good (75–89%).
  good,

  /// Plant health is moderate and needs attention (50–74%).
  moderate,

  /// Plant health is poor (25–49%).
  poor,

  /// Plant health is critically low and requires immediate action (0–24%).
  critical,
}

/// Result of a single Growth Health Score computation.
class HealthScoreResult {
  /// Creates a [HealthScoreResult] with the computed [score], [status],
  /// per-component [componentScores], and the [computedAt] timestamp.
  const HealthScoreResult({
    required this.score,
    required this.status,
    required this.componentScores,
    required this.computedAt,
  });

  /// Overall health score as a percentage (0–100).
  final double score;

  /// Categorised health level derived from the score.
  final HealthStatus status;

  /// Individual scores for each tracked [SensorKey].
  final Map<SensorKey, double> componentScores;

  /// Timestamp when this score was computed.
  final DateTime computedAt;

  /// Whether the score is critically low (below 25).
  bool get isCritical => score < 25;

  /// Whether the score is in poor/critical range (below 50).
  bool get isDanger => score < 50;

  /// Whether the score is excellent (90 or above).
  bool get isOptimal => score >= 90;
}

/// Pure domain logic — zero Flutter imports, fully testable.
/// Computes an overall plant health score from sensor readings.
class GrowthHealthScore {
  static const Map<SensorKey, double> _weights = {
    SensorKey.soilMoisture: 0.50,
    SensorKey.temperature: 0.20,
    SensorKey.humidity: 0.30,
  };

  /// Computes a [HealthScoreResult] from the given [readings] and [config].
  /// Uses stepped scoring bands weighted by each sensor's importance.
  static HealthScoreResult compute(
    Map<SensorKey, SensorReading> readings,
    HealthConfig config,
  ) {
    final scores = <SensorKey, double>{};

    final moisture = readings[SensorKey.soilMoisture]?.value;
    if (moisture != null) {
      scores[SensorKey.soilMoisture] = _soilScore(moisture) / 100.0;
    }

    final temp = readings[SensorKey.temperature]?.value;
    if (temp != null) {
      scores[SensorKey.temperature] = _temperatureScore(temp) / 100.0;
    }

    final humidity = readings[SensorKey.humidity]?.value;
    if (humidity != null) {
      scores[SensorKey.humidity] = _humidityScore(humidity) / 100.0;
    }

    var totalWeight = 0.0;
    var weightedSum = 0.0;
    for (final entry in scores.entries) {
      final weight = _weights[entry.key] ?? 0.0;
      weightedSum += entry.value * weight;
      totalWeight += weight;
    }

    final score = totalWeight > 0 ? (weightedSum / totalWeight) * 100 : 0.0;

    return HealthScoreResult(
      score: score.clamp(0.0, 100.0),
      status: _statusFrom(score),
      componentScores: scores,
      computedAt: DateTime.now(),
    );
  }

  static double _temperatureScore(double temp) {
    if (temp < 10) return 0;
    if (temp < 15) return 30;
    if (temp < 20) return 70;
    if (temp <= 30) return 100;
    if (temp <= 35) return 70;
    if (temp <= 40) return 30;
    return 0;
  }

  static double _humidityScore(double hum) {
    if (hum < 30) return 0;
    if (hum < 40) return 30;
    if (hum < 50) return 60;
    if (hum < 60) return 80;
    if (hum <= 70) return 100;
    if (hum <= 80) return 80;
    if (hum <= 90) return 50;
    return 20;
  }

  static double _soilScore(double soil) {
    if (soil < 10) return 0;
    if (soil < 20) return 30;
    if (soil < 30) return 70;
    if (soil <= 60) return 100;
    if (soil <= 75) return 80;
    if (soil <= 90) return 40;
    return 10;
  }

  static HealthStatus _statusFrom(double score) => switch (score) {
    >= 90 => HealthStatus.excellent,
    >= 75 => HealthStatus.good,
    >= 50 => HealthStatus.moderate,
    >= 25 => HealthStatus.poor,
    _ => HealthStatus.critical,
  };
}
