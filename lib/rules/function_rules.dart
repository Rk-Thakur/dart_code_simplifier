import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Simplifies: void f({int? x}) { if (x == null) x = 0; } -> void f({int x = 0}) { }
class OptionalParameterRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    // Complex pattern - requires analyzing function body for null checks
    // Placeholder for now
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Converted nullable parameter with null check to optional parameter with default';
  }
}

/// Simplifies: int add(int a, int b) { return a + b; } -> int add(int a, int b) => a + b;
class ArrowFunctionRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! FunctionDeclaration) return false;
    final func = node;
    final body = func.functionExpression.body;
    if (body is! BlockFunctionBody) return false;
    
    final block = body.block;
    if (block.statements.length != 1) return false;
    
    final stmt = block.statements.first;
    if (stmt is! ReturnStatement) return false;
    
    final returnStmt = stmt;
    return returnStmt.expression != null;
  }

  @override
  SourceEdit apply(AstNode node) {
    final func = node as FunctionDeclaration;
    final returnType = func.returnType?.toSource() ?? '';
    final name = func.name.lexeme;
    final params = func.functionExpression.parameters?.toSource() ?? '()';
    final body = func.functionExpression.body as BlockFunctionBody;
    final returnStmt = body.block.statements.first as ReturnStatement;
    final expr = returnStmt.expression?.toSource() ?? '';
    
    final newCode = '$returnType $name$params => $expr;';
    return SourceEdit(node.offset, node.length, newCode);
  }

  @override
  String explanation(AstNode node) {
    return 'Converted function with single return to arrow function';
  }
}

/// Simplifies: void f(int unused) { ... } -> void f() { ... } (when unused)
class RemoveUnusedParameterRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.aggressive;

  @override
  bool canApply(AstNode node) {
    // Requires semantic analysis to check if parameter is used
    // Placeholder for now
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Removed unused parameter';
  }
}

/// Simplifies: int f() { return 42; } -> int f() => 42;
class InlineSingleReturnFunctionRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    // Similar to ArrowFunctionRule but handles edge cases
    return false; // Covered by ArrowFunctionRule
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Inlined single return function';
  }
}

/// Simplifies: (x) { return x * 2; } -> (x) => x * 2
class SimplifyLambdaRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! FunctionExpression) return false;
    final func = node;
    final body = func.body;
    if (body is! BlockFunctionBody) return false;
    
    final block = body.block;
    if (block.statements.length != 1) return false;
    
    final stmt = block.statements.first;
    if (stmt is! ReturnStatement) return false;
    
    final returnStmt = stmt;
    return returnStmt.expression != null;
  }

  @override
  SourceEdit apply(AstNode node) {
    final func = node as FunctionExpression;
    final params = func.parameters?.toSource() ?? '()';
    final body = func.body as BlockFunctionBody;
    final returnStmt = body.block.statements.first as ReturnStatement;
    final expr = returnStmt.expression?.toSource() ?? '';
    
    final newCode = '$params => $expr';
    return SourceEdit(node.offset, node.length, newCode);
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified lambda to arrow function';
  }
}

