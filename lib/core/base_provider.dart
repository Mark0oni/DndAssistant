import 'package:flutter/material.dart';
import 'utils/error_handler.dart';

/// Базовый класс для всех Providers с общими методами управления состоянием
abstract class BaseProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  /// Устанавливает состояние загрузки
  void setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  /// Устанавливает ошибку
  void setError(String? error) {
    if (_error != error) {
      _error = error;
      notifyListeners();
    }
  }

  /// Очищает ошибку
  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  /// Выполняет операцию с обработкой ошибок и состояния загрузки
  Future<T?> executeWithLoading<T>(Future<T> Function() operation) async {
    setLoading(true);
    clearError();
    try {
      final result = await operation();
      return result;
    } catch (e) {
      setError(ErrorHandler.message(e));
      return null;
    } finally {
      setLoading(false);
    }
  }

  /// Выполняет операцию без изменения состояния загрузки
  Future<T?> execute<T>(Future<T> Function() operation) async {
    clearError();
    try {
      final result = await operation();
      return result;
    } catch (e) {
      setError(ErrorHandler.message(e));
      return null;
    }
  }

  /// Сбрасывает состояние провайдера
  void reset() {
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
