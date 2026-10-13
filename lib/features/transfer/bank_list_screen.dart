import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/demo_seed.dart';
import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/jc_app_bar.dart';
import 'transfer_widgets.dart';

/// Daftar Bank tujuan (off us). Mengembalikan kode bank lewat `context.pop(code)`.
class BankListScreen extends StatefulWidget {
  const BankListScreen({super.key});
  @override
  State<BankListScreen> createState() => _BankListScreenState();
}

class _BankListScreenState extends State<BankListScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final banks = DemoSeed.otherBanks.where((b) => b.name.toLowerCase().contains(_q.toLowerCase())).toList();
    return Scaffold(
      appBar: const JcAppBar(title: 'Daftar Bank'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              height: 44,
              decoration: cardDeco(p),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      autofocus: false,
                      onChanged: (v) => setState(() => _q = v),
                      style: AppText.label.copyWith(color: p.text, fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Temukan Bank',
                        hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                      ),
                    ),
                  ),
                  Icon(Icons.search_rounded, color: p.primary),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: banks.length,
              itemBuilder: (_, i) => StaggerIn(
                index: i,
                delayStep: const Duration(milliseconds: 30),
                offsetY: .2,
                child: Pressable(
                  scale: .98,
                  onTap: () => context.pop(banks[i].code),
                  child: Container(
                    height: 50,
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: p.divider)),
                    ),
                    child: Text(banks[i].name, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
