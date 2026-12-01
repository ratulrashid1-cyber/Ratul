/// Conservative quit metrics: only explicitly tracked days count as observed.
int calculateAvoidedCigarettes({
  required int baselinePerDay,
  required Map<String, int> dailyCounts,
  required String fromDate,
  required String throughDate,
}) {
  if (baselinePerDay <= 0 || fromDate.compareTo(throughDate) > 0) return 0;

  return dailyCounts.entries
      .where((entry) =>
          entry.key.compareTo(fromDate) >= 0 &&
          entry.key.compareTo(throughDate) <= 0)
      .fold<int>(0, (total, entry) {
    final avoided = baselinePerDay - entry.value;
    return total + (avoided > 0 ? avoided : 0);
  });
}
