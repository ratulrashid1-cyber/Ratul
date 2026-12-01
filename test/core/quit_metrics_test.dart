import 'package:flutter_test/flutter_test.dart';
import 'package:quitly/core/quit_metrics.dart';

void main() {
  group('calculateAvoidedCigarettes', () {
    test('counts only explicitly tracked days', () {
      expect(
        calculateAvoidedCigarettes(
          baselinePerDay: 10,
          dailyCounts: {'2026-12-01': 4},
          fromDate: '2026-12-01',
          throughDate: '2026-12-03',
        ),
        6,
      );
    });

    test('does not count missing days as smoke-free', () {
      expect(
        calculateAvoidedCigarettes(
          baselinePerDay: 10,
          dailyCounts: {'2026-12-01': 10},
          fromDate: '2026-12-01',
          throughDate: '2026-12-03',
        ),
        0,
      );
    });

    test('clamps days above baseline to zero avoided', () {
      expect(
        calculateAvoidedCigarettes(
          baselinePerDay: 5,
          dailyCounts: {'2026-12-01': 8},
          fromDate: '2026-12-01',
          throughDate: '2026-12-01',
        ),
        0,
      );
    });

    test('ignores entries outside the selected date range', () {
      expect(
        calculateAvoidedCigarettes(
          baselinePerDay: 10,
          dailyCounts: {'2026-11-30': 0, '2026-12-02': 2, '2026-12-04': 0},
          fromDate: '2026-12-01',
          throughDate: '2026-12-03',
        ),
        8,
      );
    });
  });
}
