/// Stable category identifiers used for storage and AI validation.
enum ExpenseCategory {
  food,
  transport,
  groceries,
  bills,
  health,
  education,
  shopping,
  entertainment,
  other;

  static ExpenseCategory? fromValue(String? value) {
    for (final category in values) {
      if (category.name == value) return category;
    }
    return null;
  }
}
