import 'package:flutter/material.dart';

class NavigationService {
  NavigationService._internal();
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  NavigatorState get _navigator => navigatorKey.currentState!;

  Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return _navigator.pushNamed(routeName, arguments: arguments);
  }

  Future<dynamic> replaceTo(String routeName, {Object? arguments}) {
    return _navigator.pushReplacementNamed(routeName, arguments: arguments);
  }

  Future<dynamic> pushAndClearStack(String routeName, {Object? arguments}) {
    return _navigator.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  void goBack([dynamic result]) {
    if (_navigator.canPop()) _navigator.pop(result);
  }
}
