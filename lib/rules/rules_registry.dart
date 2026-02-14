import 'boolean_rules.dart';
import 'control_flow_rules.dart';
import 'collection_rules.dart';
import 'null_safety_rules.dart';
import 'function_rules.dart';
import 'flutter_widget_rules.dart';
import 'string_rules.dart';
import 'number_rules.dart';
import 'loop_rules.dart';
import 'expression_rules.dart';
import 'variable_rules.dart';
import 'type_rules.dart';
import 'simplification_rule.dart';
import '../engine/simplifier.dart';

/// Registry of all available simplification rules.
///
/// This class provides access to all simplification rules organized by
/// category and allows filtering rules by [SimplificationLevel].
class RuleRegistry {
  /// All available simplification rules.
  static List<SimplificationRule> all = [
    // Boolean Rules (5)
    BooleanReturnRule(),
    DoubleNegationRule(),
    ComparisonToTrueRule(),
    ComparisonToFalseRule(),
    TernaryBooleanRule(),
    
    // Control Flow Rules (4)
    EarlyReturnRule(),
    RemoveEmptyElseRule(),
    MergeNestedIfRule(),
    InlineVariableRule(),
    
    // Collection Rules (4)
    LoopToMapRule(),
    WhereMapMergeRule(),
    ListAddAllRule(),
    SetConversionRule(),
    
    // Null Safety Rules (3)
    NullAwareCallRule(),
    NullCoalescingAssignRule(),
    NullCheckSimplifyRule(),
    
    // Function Rules (5)
    OptionalParameterRule(),
    ArrowFunctionRule(),
    RemoveUnusedParameterRule(),
    InlineSingleReturnFunctionRule(),
    SimplifyLambdaRule(),
    
    // Flutter Widget Rules (5)
    AddConstRule(),
    ExtractWidgetRule(),
    PaddingShortcutRule(),
    SizedBoxSimplifyRule(),
    ContainerDecorationRule(),
    
    // String Rules (4)
    StringConcatenationRule(),
    StringIsEmptyRule(),
    StringLengthZeroRule(),
    StringIsNotEmptyRule(),
    
    // Number/Math Rules (7)
    MultiplyByOneRule(),
    MultiplyByZeroRule(),
    AddZeroRule(),
    SubtractZeroRule(),
    DivideByOneRule(),
    ModuloOneRule(),
    CompareToZeroRule(),
    
    // Loop Rules (5)
    ForLoopToForInRule(),
    WhileTrueBreakRule(),
    PostIncrementToPreIncrementRule(),
    ForEachToForInRule(),
    IndexedAccessToForInRule(),
    
    // Expression Rules (9)
    UnnecessaryParenthesesRule(),
    AndTrueRule(),
    AndFalseRule(),
    OrTrueRule(),
    OrFalseRule(),
    DeMorgansLawRule(),
    NullCheckAndPropertyAccessRule(),
    TernarySameValueRule(),
    CompareToSelfRule(),
    
    // Variable Rules (5)
    VarToFinalRule(),
    SeparateDeclarationAndAssignmentRule(),
    DuplicateInitializationRule(),
    UnusedVariableRule(),
    ConstantReuseRule(),
    
    // Type Rules (6)
    UnnecessaryCastRule(),
    IsTypeAsTypeRule(),
    RuntimeTypeComparisonRule(),
    ListConstructorToLiteralRule(),
    MapConstructorToLiteralRule(),
    SetConstructorToLiteralRule(),
  ];

  /// Returns all rules that can be applied at the given [level] or lower.
  ///
  /// Rules are filtered based on their [SimplificationRule.level] property,
  /// returning only rules that are safe to apply at the specified level.
  static List<SimplificationRule> byLevel(SimplificationLevel level) {
    return all.where((r) => r.level.index <= level.index).toList();
  }
}
