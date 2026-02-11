import 'package:analyzer/dart/ast/ast.dart';
import '../engine/simplifier.dart';
import '../utils/source_edit.dart';

abstract class SimplificationRule {
  SimplificationLevel get level;
  bool canApply(AstNode node);
  SourceEdit apply(AstNode node);
  String explanation(AstNode node);
}
