import 'package:analyzer/dart/ast/ast.dart';
import '../engine/simplifier.dart';
import '../utils/source_edit.dart';

/// Base interface for all simplification rules.
///
/// A rule inspects AST nodes and, when applicable, returns a [SourceEdit]
/// that replaces a range of source code with a simplified equivalent,
/// along with a human‑readable explanation.
abstract class SimplificationRule {
  /// The aggressiveness / safety level of this rule.
  SimplificationLevel get level;

  /// Returns `true` if this rule can be applied to the given [node].
  bool canApply(AstNode node);

  /// Returns a [SourceEdit] describing how to transform the given [node].
  ///
  /// Only called when [canApply] has returned `true` for the same node.
  SourceEdit apply(AstNode node);

  /// Returns a human‑readable explanation of the transformation.
  String explanation(AstNode node);
}
