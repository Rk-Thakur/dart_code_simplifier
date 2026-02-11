import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// Simplifies: x != null ? x.method() : null -> x?.method()
class NullAwareCallRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! ConditionalExpression) return false;
    final expr = node;
    final condition = expr.condition;
    final thenExpr = expr.thenExpression;
    final elseExpr = expr.elseExpression;
    
    // Check for x != null pattern
    if (condition is! BinaryExpression) return false;
    final binCond = condition;
    if (binCond.operator.type != TokenType.BANG_EQ) return false;
    if (binCond.rightOperand is! NullLiteral) return false;
    
    // Check if else is null
    if (elseExpr is! NullLiteral) return false;
    
    // Check if then is a method call on the same variable
    if (thenExpr is! MethodInvocation) return false;
    final methodCall = thenExpr;
    if (methodCall.target is! SimpleIdentifier) return false;
    
    final leftOp = binCond.leftOperand;
    if (leftOp is! SimpleIdentifier) return false;
    final leftId = leftOp;
    final condVar = leftId.name;
    final callTarget = methodCall.target;
    if (callTarget is! SimpleIdentifier) return false;
    final callId = callTarget;
    final callVar = callId.name;
    return condVar == callVar;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as ConditionalExpression;
    final condition = expr.condition as BinaryExpression;
    final thenExpr = expr.thenExpression as MethodInvocation;
    
    final varName = (condition.leftOperand as SimpleIdentifier).name;
    final methodName = thenExpr.methodName.name;
    final args = thenExpr.argumentList.toSource();
    
    return SourceEdit(
      node.offset,
      node.length,
      '$varName?.$methodName$args',
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Converted null check to null-aware operator';
  }
}

/// Simplifies: x = x ?? value -> x ??= value
class NullCoalescingAssignRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! AssignmentExpression) return false;
    final assign = node;
    if (assign.operator.type != TokenType.EQ) return false;
    
    final left = assign.leftHandSide;
    final right = assign.rightHandSide;
    
    if (left is! SimpleIdentifier || right is! BinaryExpression) return false;
    final binRight = right;
    if (binRight.operator.type != TokenType.QUESTION_QUESTION) return false;
    
    final leftId = left;
    final leftVar = leftId.name;
    final rightLeft = binRight.leftOperand;
    if (rightLeft is! SimpleIdentifier) return false;
    final rightId = rightLeft;
    final rightVar = rightId.name;
    
    return leftVar == rightVar;
  }

  @override
  SourceEdit apply(AstNode node) {
    final assign = node as AssignmentExpression;
    final left = assign.leftHandSide as SimpleIdentifier;
    final right = assign.rightHandSide as BinaryExpression;
    
    final leftId = left;
    final varName = leftId.name;
    final defaultValue = right.rightOperand.toSource();
    
    return SourceEdit(
      node.offset,
      node.length,
      '$varName ??= $defaultValue',
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Converted to null-coalescing assignment operator';
  }
}

/// Simplifies: if (x != null) { ... x ... } -> if (x != null) { ... x! ... } or better null-aware
class NullCheckSimplifyRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    // Complex pattern matching - requires analyzing variable promotion
    // Placeholder for now
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified null check pattern';
  }
}

