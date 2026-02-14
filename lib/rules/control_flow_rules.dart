import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Simplifies: if (condition) { return x; } return y; -> if (condition) return x; return y;
class EarlyReturnRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    // This is a placeholder - early return detection is complex
    // and requires context from parent nodes
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified to early return pattern';
  }
}

/// Simplifies: if (x) { ... } else { } -> if (x) { ... }
class RemoveEmptyElseRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! IfStatement) return false;
    final ifStmt = node;
    if (ifStmt.elseStatement == null) return false;
    final elseSrc = ifStmt.elseStatement!.toSource().trim();
    return elseSrc.isEmpty || elseSrc == '{}' || elseSrc == ';';
  }

  @override
  SourceEdit apply(AstNode node) {
    final ifStmt = node as IfStatement;
    // Extract condition from source
    final source = ifStmt.toSource();
    final thenStart = source.indexOf('{');
    final condition = source.substring(4, thenStart).trim();
    final thenStmt = ifStmt.thenStatement.toSource();
    final newCode = 'if ($condition) $thenStmt';
    return SourceEdit(node.offset, node.length, newCode);
  }

  @override
  String explanation(AstNode node) {
    return 'Removed empty else clause';
  }
}

/// Simplifies: if (x) { if (y) { ... } } -> if (x && y) { ... }
class MergeNestedIfRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    if (node is! IfStatement) return false;
    final ifStmt = node;
    if (ifStmt.thenStatement is! Block) return false;
    final block = ifStmt.thenStatement as Block;
    if (block.statements.length != 1) return false;
    return block.statements.first is IfStatement &&
        ifStmt.elseStatement == null;
  }

  @override
  SourceEdit apply(AstNode node) {
    final outerIf = node as IfStatement;
    final innerIf = outerIf.thenStatement as Block;
    final nestedIf = innerIf.statements.first as IfStatement;
    
    // Extract conditions from source
    final outerSource = outerIf.toSource();
    final outerThenStart = outerSource.indexOf('{');
    final outerCond = outerSource.substring(4, outerThenStart).trim();
    
    final innerSource = nestedIf.toSource();
    final innerThenStart = innerSource.indexOf('{');
    final innerCond = innerSource.substring(4, innerThenStart).trim();
    final body = nestedIf.thenStatement.toSource();
    
    final newCode = 'if ($outerCond && $innerCond) $body';
    return SourceEdit(node.offset, node.length, newCode);
  }

  @override
  String explanation(AstNode node) {
    return 'Merged nested if statements';
  }
}

/// Simplifies: var x = value; return x; -> return value;
class InlineVariableRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    // This requires analyzing variable usage across statements
    // Simplified version: only handle immediate return after declaration
    if (node is! VariableDeclarationStatement) return false;
    final decl = node;
    if (decl.variables.variables.length != 1) return false;
    final variable = decl.variables.variables.first;
    if (variable.initializer == null) return false;
    
    // Check if next sibling is a return using this variable
    final parent = node.parent;
    if (parent is! Block) return false;
    final block = parent;
    final index = block.statements.indexOf(node);
    if (index < 0 || index + 1 >= block.statements.length) return false;
    
    final nextStmt = block.statements[index + 1];
    if (nextStmt is! ReturnStatement) return false;
    final returnStmt = nextStmt;
    if (returnStmt.expression is! SimpleIdentifier) return false;
    
    final returnId = returnStmt.expression as SimpleIdentifier;
    // Compare identifier names - convert both to String
    final returnName = returnId.name;
    // variable.name is a Token, so get its lexeme (the actual string)
    final variableName = variable.name.lexeme;
    return returnName == variableName;
  }

  @override
  SourceEdit apply(AstNode node) {
    final decl = node as VariableDeclarationStatement;
    final variable = decl.variables.variables.first;
    final value = variable.initializer!.toSource();
    
    final parent = node.parent as Block;
    final index = parent.statements.indexOf(node);
    final returnStmt = parent.statements[index + 1] as ReturnStatement;
    
    // Replace both statements with single return
    final start = node.offset;
    final end = returnStmt.end;
    final length = end - start;
    final newCode = 'return $value;';
    
    return SourceEdit(start, length, newCode);
  }

  @override
  String explanation(AstNode node) {
    return 'Inlined variable used only in immediate return';
  }
}

