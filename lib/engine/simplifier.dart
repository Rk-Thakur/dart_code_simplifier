import 'package:analyzer/dart/analysis/utilities.dart';
import 'visitor.dart';
import '../rules/rules_registry.dart';
import '../utils/source_edit.dart';
import '../utils/metrics.dart';

enum SimplificationLevel {
  safe,      // Guaranteed no behavioral change
  moderate,  // Likely safe, minor structural change
  aggressive // May require developer review
}

class DartCodeSimplifier {
  final SimplificationLevel level;

  DartCodeSimplifier(this.level);

  SimplificationResult simplify(String source) {
    final stopwatch = Stopwatch()..start();
    
    final unit = parseString(content: source).unit;
    final rules = RuleRegistry.byLevel(level);

    final visitor = SimplifierVisitor(rules);
    visitor.visit(unit);

    final newSource = applyEdits(source, visitor.edits);
    
    stopwatch.stop();

    // Calculate metrics
    final linesBefore = source.split('\n').length;
    final linesAfter = newSource.split('\n').length;
    final charactersBefore = source.length;
    final charactersAfter = newSource.length;
    
    // Count rules used
    final rulesUsed = <String, int>{};
    for (final explanation in visitor.explanations) {
      // Extract rule name from explanation (simplified)
      final ruleName = explanation.split(':').first.trim();
      rulesUsed[ruleName] = (rulesUsed[ruleName] ?? 0) + 1;
    }

    final metrics = SimplificationMetrics(
      linesBefore: linesBefore,
      linesAfter: linesAfter,
      rulesApplied: visitor.explanations.length,
      rulesUsed: rulesUsed,
      processingTime: stopwatch.elapsed,
      charactersBefore: charactersBefore,
      charactersAfter: charactersAfter,
    );

    return SimplificationResult(
      code: newSource,
      explanations: visitor.explanations,
      metrics: metrics,
    );
  }
}

class SimplificationResult {
  final String code;
  final List<String> explanations;
  final SimplificationMetrics metrics;

  SimplificationResult({
    required this.code,
    required this.explanations,
    required this.metrics,
  });
}

String applyEdits(String source, List<SourceEdit> edits) {
  // Remove overlapping edits (keep the one with higher offset)
  final nonOverlapping = <SourceEdit>[];
  edits.sort((a, b) => b.offset.compareTo(a.offset));
  
  for (final edit in edits) {
    bool overlaps = false;
    for (final existing in nonOverlapping) {
      // Check if edits overlap
      final editEnd = edit.offset + edit.length;
      final existingEnd = existing.offset + existing.length;
      if ((edit.offset >= existing.offset && edit.offset < existingEnd) ||
          (editEnd > existing.offset && editEnd <= existingEnd) ||
          (edit.offset <= existing.offset && editEnd >= existingEnd)) {
        overlaps = true;
        break;
      }
    }
    if (!overlaps) {
      nonOverlapping.add(edit);
    }
  }
  
  // Apply edits from end to start to preserve offsets
  for (final edit in nonOverlapping) {
    source = source.replaceRange(
      edit.offset,
      edit.offset + edit.length,
      edit.replacement,
    );
  }
  return source;
}
