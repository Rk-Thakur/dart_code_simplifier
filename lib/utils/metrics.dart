/// Metrics for tracking simplification results.
class SimplificationMetrics {
  /// Number of lines in the source code before simplification.
  final int linesBefore;
  /// Number of lines in the simplified code.
  final int linesAfter;
  /// Total number of rules applied.
  final int rulesApplied;
  /// A map where keys are rule names and values are the number of times each rule was applied.
  final Map<String, int> rulesUsed;
  /// The time taken to process the simplification.
  final Duration processingTime;
  /// Number of characters in the source code before simplification.
  final int charactersBefore;
  /// Number of characters in the simplified code.
  final int charactersAfter;

  /// Creates a [SimplificationMetrics] instance.
  SimplificationMetrics({
    required this.linesBefore,
    required this.linesAfter,
    required this.rulesApplied,
    required this.rulesUsed,
    required this.processingTime,
    required this.charactersBefore,
    required this.charactersAfter,
  });

  /// The number of lines reduced.
  int get linesReduced => linesBefore - linesAfter;
  /// The number of characters reduced.
  int get charactersReduced => charactersBefore - charactersAfter;
  /// The percentage of lines reduced.
  double get linesReductionPercent => 
      linesBefore > 0 ? (linesReduced / linesBefore) * 100 : 0.0;
  /// The percentage of characters reduced.
  double get charactersReductionPercent => 
      charactersBefore > 0 ? (charactersReduced / charactersBefore) * 100 : 0.0;

  /// Converts the metrics to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
    'linesBefore': linesBefore,
    'linesAfter': linesAfter,
    'linesReduced': linesReduced,
    'linesReductionPercent': linesReductionPercent,
    'charactersBefore': charactersBefore,
    'charactersAfter': charactersAfter,
    'charactersReduced': charactersReduced,
    'charactersReductionPercent': charactersReductionPercent,
    'rulesApplied': rulesApplied,
    'rulesUsed': rulesUsed,
    'processingTimeMs': processingTime.inMilliseconds,
  };

  @override
  String toString() {
    return '''
Simplification Metrics:
  Lines: $linesBefore → $linesAfter (${linesReduced > 0 ? '-' : '+'}${linesReduced.abs()}, ${linesReductionPercent.toStringAsFixed(1)}%)
  Characters: $charactersBefore → $charactersAfter (${charactersReduced > 0 ? '-' : '+'}${charactersReduced.abs()}, ${charactersReductionPercent.toStringAsFixed(1)}%)
  Rules Applied: $rulesApplied
  Processing Time: ${processingTime.inMilliseconds}ms
''';
  }
}

