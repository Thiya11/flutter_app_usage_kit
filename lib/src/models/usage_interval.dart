/// Interval granularity used when querying aggregated usage statistics.
enum UsageInterval {
  /// Aggregated over a single calendar day.
  daily,

  /// Aggregated over a calendar week.
  weekly,

  /// Aggregated over a calendar month.
  monthly,

  /// Aggregated over a calendar year.
  yearly,

  /// Android picks the most appropriate interval for the requested time range.
  bestFit,
}
