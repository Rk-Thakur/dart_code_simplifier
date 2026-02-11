/// Represents a single change in the code
class CodeChange {
  final int lineNumber;
  final String before;
  final String after;
  final String ruleName;
  final String explanation;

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

/// Unified diff format generator
class DiffGenerator {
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

