/// Расширения для работы со списками
extension ListExtensions<T> on List<T> {
  /// Добавить элемент если его еще нет
  void addIfNotExists(T item) {
    if (!contains(item)) {
      add(item);
    }
  }

  /// Удалить элемент если он есть
  void removeIfExists(T item) {
    if (contains(item)) {
      remove(item);
    }
  }

  /// Обновить элемент по условию
  void updateWhere(bool Function(T) test, T Function(T) update) {
    final index = indexWhere(test);
    if (index != -1) {
      this[index] = update(this[index]);
    }
  }
}

