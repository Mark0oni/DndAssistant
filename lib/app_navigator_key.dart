import 'package:flutter/material.dart';

/// Ключ навигатора для доступа к контексту провайдеров вне виджетов (синхронизация уведомлений между клиентом и сервером)
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
