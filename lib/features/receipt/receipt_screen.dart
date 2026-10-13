import 'package:flutter/material.dart';

/// Placeholder — diganti di Task 9.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.txnId});
  final String txnId;
  @override
  Widget build(BuildContext context) => const Scaffold(key: ValueKey('receipt-screen'));
}
