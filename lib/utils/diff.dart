/// Represents a single change in the code for diff generation.
class CodeChange {
  /// The line number where the change occurred.
  final int lineNumber;
  /// The original line content.
  final String before;
  /// The simplified line content.
  final String after;
  /// The name of the rule that caused this change.
  final String ruleName;
  /// The explanation for this change.
  final String explanation;

  /// Creates a [CodeChange] instance.
  CodeChange({
    required this.lineNumber,
    required this.before,
    required this.after,
    required this.ruleName,
    required this.explanation,
  });

  @override
  String toString() {
    return '''
Line $lineNumber ($ruleName):
  - $before
  + $after
  $explanation
''';
  }
}

/// Unified diff format generator.
class DiffGenerator {
  /// Generates a unified diff string between the original and simplified code.
  ///
  /// [original] is the original source code.
  /// [simplified] is the simplified source code.
  /// [changes] is a list of [CodeChange] objects detailing the modifications.
  static String generateUnifiedDiff(
    String original,
    String simplified,
    List<CodeChange> changes,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('--- original');
    buffer.writeln('+++ simplified');
    
    for (final change in changes) {
      buffer.writeln('@@ -${change.lineNumber} +${change.lineNumber} @@');
      buffer.writeln('-${change.before}');
      buffer.writeln('+${change.after}');
    }
    
    return buffer.toString();
  }

  /// Generates a side-by-side diff string between the original and simplified code.
  ///
  /// [original] is the original source code.
  /// [simplified] is the simplified source code.
  /// [changes] is a list of [CodeChange] objects detailing the modifications.
  static String generateSideBySideDiff(
    String original,
    String simplified,
    List<CodeChange> changes,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('Original | Simplified');
    buffer.writeln('---------|-----------');
    
    for (final change in changes) {
      buffer.writeln('${change.before} | ${change.after}');
    }
    
    return buffer.toString();
  }
}

