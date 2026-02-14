import 'package:analyzer/dart/ast/ast.dart';
import '../rules/simplification_rule.dart';
import '../utils/source_edit.dart';

/// AST visitor that applies a collection of [SimplificationRule]s.
///
/// This visitor walks the AST, asking each rule whether it can apply to
/// the current node. When a rule matches, it records a [SourceEdit] and
/// a corresponding explanation and skips visiting that node's children.
class SimplifierVisitor {
  /// The list of simplification rules to apply.
  final List<SimplificationRule> rules;
  /// The list of source edits collected during AST traversal.
  final List<SourceEdit> edits = [];
  /// The list of explanations for each applied rule.
  final List<String> explanations = [];
  final Set<AstNode> _processedNodes = {};

  /// Creates a new visitor that will use the given [rules].
  SimplifierVisitor(this.rules);

  /// Starts visiting the given AST [node].
  void visit(AstNode node) {
    _visitNode(node);
  }

  void _visitNode(AstNode node) {
    // Skip if this node or any parent has already been processed
    if (_isNodeOrParentProcessed(node)) {
      _visitChildren(node);
      return;
    }

    // Try to apply rules in order (first match wins)
    for (final rule in rules) {
      try {
        if (rule.canApply(node)) {
          final edit = rule.apply(node);
          edits.add(edit);
          explanations.add(rule.explanation(node));
          _processedNodes.add(node);
          // Don't visit children if we've transformed this node
          return;
        }
      } catch (e) {
        // Skip rules that throw (e.g., UnimplementedError)
        continue;
      }
    }
    
    _visitChildren(node);
  }

  void _visitChildren(AstNode node) {
    for (final child in node.childEntities) {
      if (child is AstNode) {
        _visitNode(child);
      }
    }
  }

  bool _isNodeOrParentProcessed(AstNode node) {
    AstNode? current = node;
    while (current != null) {
      if (_processedNodes.contains(current)) {
        return true;
      }
      current = current.parent;
    }
    return false;
  }
}
