import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'domain/billing.dart';
import 'features/bill/bill_confirm_screen.dart';
import 'features/bill/ewallet_screens.dart';
import 'features/bill/menu_utama_screen.dart';
import 'features/bill/pdam_bpjs_screens.dart';
import 'features/bill/pln_screens.dart';
import 'features/bill/pulsa_screen.dart';
import 'domain/lifestyle.dart';
import 'features/cardless/cardless_screens.dart';
import 'features/history/history_screen.dart';
import 'features/lifestyle/lifestyle_screens.dart';
import 'features/qris/qris_screens.dart';
import 'features/home/home_screen.dart';
import 'features/login/login_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/staff/staff_screen.dart';
import 'features/receipt/receipt_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/tax/tax_screens.dart';
import 'features/transfer/amount_screen.dart';
import 'features/transfer/confirm_screen.dart';
import 'features/transfer/mpin_screen.dart';
import 'features/transfer/bank_list_screen.dart';
import 'features/transfer/transfer_form_screen.dart';
import 'features/transfer/transfer_home_screen.dart';
import 'state/bill_flow.dart';
import 'state/demo_store.dart';
import 'widgets/page_transitions.dart';

import 'package:provider/provider.dart';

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
    GoRoute(path: '/menu', pageBuilder: (_, s) => slidePage(s, const MenuUtamaScreen())),
    GoRoute(path: '/settings', pageBuilder: (_, s) => slidePage(s, const SettingsScreen())),
    GoRoute(path: '/settings/profil', pageBuilder: (_, s) => slidePage(s, const ProfileScreen())),
    GoRoute(path: '/settings/rekening', pageBuilder: (_, s) => slidePage(s, const AccountInfoScreen())),
    GoRoute(path: '/pajak', pageBuilder: (_, s) => slidePage(s, const PajakMenuScreen())),
    GoRoute(path: '/pajak/pbb', pageBuilder: (_, s) => slidePage(s, const PbbRegionScreen())),
    GoRoute(
      path: '/pajak/pbb/form',
      pageBuilder: (_, s) => slidePage(s, s.extra is PbbArgs ? PbbFormScreen(args: s.extra! as PbbArgs) : const PbbRegionScreen()),
    ),
    GoRoute(
      path: '/pajak/pbb/periode',
      pageBuilder: (_, s) => slidePage(
        s,
        s.extra is PbbArgs && (s.extra! as PbbArgs).nop != null ? PbbPeriodScreen(args: s.extra! as PbbArgs) : const PbbRegionScreen(),
      ),
    ),
    GoRoute(path: '/pajak/pkb', pageBuilder: (_, s) => slidePage(s, const PkbMenuScreen())),
    GoRoute(path: '/pajak/pkb/esamsat', pageBuilder: (_, s) => slidePage(s, const EsamsatMenuScreen())),
    GoRoute(
      path: '/pajak/pkb/esamsat/form',
      pageBuilder: (_, s) => slidePage(s, EsamsatFormScreen(nopol: s.extra is String ? s.extra! as String : null)),
    ),
    GoRoute(path: '/qris', pageBuilder: (_, s) => fadePage(s, const QrisScanScreen(), ms: 400)),
    GoRoute(
      path: '/qris/pay/:i',
      pageBuilder: (_, s) => slidePage(s, QrisPayScreen(merchant: pickMerchant(int.tryParse(s.pathParameters['i'] ?? '0') ?? 0))),
    ),
    GoRoute(path: '/qris/cpm', pageBuilder: (_, s) => slidePage(s, const QrisCpmScreen())),
    GoRoute(path: '/cardless', pageBuilder: (_, s) => slidePage(s, const CardlessScreen())),
    GoRoute(path: '/cardless/tarik', pageBuilder: (_, s) => slidePage(s, const TarikTunaiScreen())),
    GoRoute(path: '/lifestyle', pageBuilder: (_, s) => slidePage(s, const LifestyleScreen())),
    GoRoute(path: '/lifestyle/wisata', pageBuilder: (_, s) => slidePage(s, const WisataScreen())),
    GoRoute(
      path: '/lifestyle/wisata/form',
      pageBuilder: (_, s) => slidePage(s, s.extra is WisataOrder ? WisataFormScreen(order: s.extra! as WisataOrder) : const WisataScreen()),
    ),
    GoRoute(
      path: '/lifestyle/wisata/:id',
      pageBuilder: (_, s) => slidePage(s, WisataDetailScreen(destination: destinationById(s.pathParameters['id']!))),
    ),
    GoRoute(path: '/bill/pulsa', pageBuilder: (_, s) => slidePage(s, const PulsaScreen())),
    GoRoute(path: '/bill/paket', pageBuilder: (_, s) => slidePage(s, const PulsaScreen(paket: true))),
    GoRoute(path: '/bill/ewallet', pageBuilder: (_, s) => slidePage(s, const EwalletMenuScreen())),
    GoRoute(
      path: '/bill/ewallet/:w',
      pageBuilder: (_, s) => slidePage(
        s,
        EwalletFormScreen(wallet: EWallet.values.firstWhere((w) => w.name == s.pathParameters['w'], orElse: () => EWallet.gopay)),
      ),
    ),
    GoRoute(path: '/bill/pln', pageBuilder: (_, s) => slidePage(s, const PlnMenuScreen())),
    GoRoute(path: '/bill/pln/token', pageBuilder: (_, s) => slidePage(s, const PlnTokenScreen())),
    GoRoute(path: '/bill/pln/tagihan', pageBuilder: (_, s) => slidePage(s, const PlnBillScreen())),
    GoRoute(path: '/bill/pdam', pageBuilder: (_, s) => slidePage(s, const PdamScreen())),
    GoRoute(path: '/bill/pdam/wilayah', pageBuilder: (_, s) => slidePage(s, const PdamRegionScreen())),
    GoRoute(path: '/bill/bpjs', pageBuilder: (_, s) => slidePage(s, const BpjsMenuScreen())),
    GoRoute(path: '/bill/bpjs/kesehatan', pageBuilder: (_, s) => slidePage(s, const BpjsFormScreen())),
    GoRoute(path: '/bill/confirm', pageBuilder: (_, s) => slidePage(s, const BillConfirmScreen())),
    GoRoute(
      path: '/bill/mpin',
      pageBuilder: (_, s) => slidePage(s, MpinScreen(commit: (ctx) => ctx.read<DemoStore>().commitBill(ctx.read<BillFlow>().draft!))),
    ),
  ],
);
