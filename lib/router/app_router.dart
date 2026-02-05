import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter buildAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        name: 'hosts',
        path: '/',
        builder: (_, __) => const Scaffold(),
      ),
    ],
  );
}

extension GoRouterRoutes on GoRouter {
  List<RouteBase> get routes => configuration.routes;
}

extension RouteBaseName on RouteBase {
  String? get name => this is GoRoute ? (this as GoRoute).name : null;
}
