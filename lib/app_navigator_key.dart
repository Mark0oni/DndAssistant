import 'package:flutter/material.dart';

/// Ключ навигатора для доступа к контексту провайдеров вне виджетов (синхронизация уведомлений).
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
