/// Represents a single textual change to apply to a source string.
///
/// The [offset] and [length] describe the range to replace, and
/// [replacement] is the new text that should appear in that range.
class SourceEdit {
  /// The starting offset (in code units) of the replaced range.
  final int offset;

  /// The length (in code units) of the replaced range.
  final int length;

  /// The replacement text.
  final String replacement;

  /// Creates a new [SourceEdit] describing a replacement in the source.
  SourceEdit(this.offset, this.length, this.replacement);
}
