import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/history/history_screen.dart';
import 'features/home/home_screen.dart';
import 'features/login/login_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/staff/staff_screen.dart';
import 'features/receipt/receipt_screen.dart';
import 'features/transfer/amount_screen.dart';
import 'features/transfer/confirm_screen.dart';
import 'features/transfer/mpin_screen.dart';
import 'features/transfer/bank_list_screen.dart';
import 'features/transfer/transfer_form_screen.dart';
import 'features/transfer/transfer_home_screen.dart';
import 'widgets/page_transitions.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', pageBuilder: (_, s) => fadePage(s, const SplashScreen())),
    GoRoute(path: '/login', pageBuilder: (_, s) => fadePage(s, const LoginScreen(), ms: 700)),
    GoRoute(path: '/home', pageBuilder: (_, s) => fadePage(s, const HomeScreen(), ms: 600)),
    GoRoute(path: '/history', pageBuilder: (_, s) => slidePage(s, const HistoryScreen())),
    GoRoute(path: '/staff', pageBuilder: (_, s) => slidePage(s, const StaffScreen())),
    GoRoute(path: '/transfer', pageBuilder: (_, s) => expandPage(s, const TransferHomeScreen())),
    GoRoute(path: '/transfer/form', pageBuilder: (_, s) => slidePage(s, const TransferFormScreen())),
    GoRoute(path: '/transfer/banks', pageBuilder: (_, s) => slidePage(s, const BankListScreen())),
    GoRoute(path: '/transfer/amount', pageBuilder: (_, s) => slidePage(s, const AmountScreen())),
    GoRoute(path: '/transfer/confirm', pageBuilder: (_, s) => slidePage(s, const ConfirmScreen())),
    GoRoute(path: '/transfer/mpin', pageBuilder: (_, s) => slidePage(s, const MpinScreen())),
    GoRoute(
      path: '/transfer/receipt/:id',
      pageBuilder: (_, s) => fadePage(s, ReceiptScreen(txnId: s.pathParameters['id']!), ms: 500),
    ),
  ],
);
