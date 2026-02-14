import 'package:analyzer/dart/analysis/utilities.dart';
import 'visitor.dart';
import '../rules/rules_registry.dart';
import '../utils/source_edit.dart';
import '../utils/metrics.dart';

/// Describes how aggressive simplification should be.
///
/// * [safe] – behavior‑preserving, conservative changes only.
/// * [moderate] – additional structural cleanups that are generally safe.
/// * [aggressive] – bolder refactorings that may require manual review.
enum SimplificationLevel {
  /// Guaranteed no behavioral change
  safe,
  /// Likely safe, minor structural change
  moderate,
  /// May require developer review
  aggressive,
}

/// High‑level API for simplifying Dart source code.
///
/// Typical usage:
/// ```dart
/// final simplifier = DartCodeSimplifier(SimplificationLevel.safe);
/// final result = simplifier.simplify(source);
/// print(result.code);
/// print(result.explanations);
/// print(result.metrics);
/// ```
class DartCodeSimplifier {
  /// The simplification level to use when applying rules.
  final SimplificationLevel level;

  /// Creates a new [DartCodeSimplifier] for the given [level].
  DartCodeSimplifier(this.level);

  /// Simplifies the given Dart [source] and returns the [SimplificationResult].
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

/// The result of running the simplifier on a piece of source code.
class SimplificationResult {
  /// The simplified Dart source code.
  final String code;

  /// Human‑readable explanations for each applied rule.
  final List<String> explanations;

  /// Metrics describing how the code changed.
  final SimplificationMetrics metrics;

  /// Creates a new [SimplificationResult].
  SimplificationResult({
    required this.code,
    required this.explanations,
    required this.metrics,
  });
}

/// Applies a list of [SourceEdit]s to [source], returning the new source.
///
/// Edits are automatically de‑duplicated for overlapping ranges and
/// applied from the end of the file toward the beginning to keep offsets
/// valid while editing.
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
