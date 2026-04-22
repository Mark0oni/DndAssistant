/// Переключение вкладок главного экрана из оверлеев (центр уведомлений и т.п.).
class HomeNavigationBus {
  HomeNavigationBus._();
  static final HomeNavigationBus instance = HomeNavigationBus._();

  void Function(int index)? _handler;

  void register(void Function(int index)? handler) {
    _handler = handler;
  }

  void goToTab(int index) {
    _handler?.call(index);
  }
}
