import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/home/home_screen.dart';
import 'features/login/login_screen.dart';
import 'features/splash/splash_screen.dart';
import 'widgets/page_transitions.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/', pageBuilder: (_, s) => fadePage(s, const SplashScreen())),
        GoRoute(path: '/login', pageBuilder: (_, s) => fadePage(s, const LoginScreen(), ms: 700)),
        GoRoute(path: '/home', pageBuilder: (_, s) => fadePage(s, const HomeScreen(), ms: 600)),
      ],
    );
