/// Metrics for tracking how a piece of code changed during simplification.
class SimplificationMetrics {
  final int linesBefore;
  final int linesAfter;
  final int rulesApplied;
  final Map<String, int> rulesUsed;
  final Duration processingTime;
  final int charactersBefore;
  final int charactersAfter;

  SimplificationMetrics({
    required this.linesBefore,
    required this.linesAfter,
    required this.rulesApplied,
    required this.rulesUsed,
    required this.processingTime,
    required this.charactersBefore,
    required this.charactersAfter,
  });

  int get linesReduced => linesBefore - linesAfter;
  int get charactersReduced => charactersBefore - charactersAfter;
  double get linesReductionPercent => 
      linesBefore > 0 ? (linesReduced / linesBefore) * 100 : 0.0;
  double get charactersReductionPercent => 
      charactersBefore > 0 ? (charactersReduced / charactersBefore) * 100 : 0.0;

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

