import 'package:lextari/features/stats/presentation/trend_metric.dart';
import 'package:lextari/ui/ui.dart';

/// Dock-style metric switcher for the 30-day trends screen.
///
/// Uses the same floating navigation bar as the app's tab bar, so the glass,
/// spring lens, press swell and drag selection are identical.
class TrendMetricSwitcher extends StatelessWidget {
  /// Creates a [TrendMetricSwitcher].
  const TrendMetricSwitcher({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// The currently active metric.
  final TrendMetric selected;

  /// Called when the user selects a different metric.
  final ValueChanged<TrendMetric> onChanged;

  static final List<NavigationDockDestination> _destinations = [
    for (final metric in TrendMetric.values)
      NavigationDockDestination(glyph: metric.icon, label: metric.label),
  ];

  @override
  Widget build(BuildContext context) {
    final trackColor = AppColors.cardSurface(context.colorScheme.brightness);
    return SizedBox(
      width: double.infinity,
      height: NavigationDock.heightOf(context),
      child: FloatingNavigationBar(
        destinations: _destinations,
        selectedIndex: selected.index,
        onSelected: (index) => onChanged(TrendMetric.values[index]),
        swellsOnPress: false,
        trackColor: trackColor,
      ),
    );
  }
}
