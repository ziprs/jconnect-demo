import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/demo_seed.dart';
import '../../domain/models.dart';
import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../state/demo_store.dart';
import '../../state/transfer_flow.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../domain/transfer_types.dart';
import 'transfer_type_grid.dart';
import 'transfer_widgets.dart';

/// Layar Transfer: pencarian, tab Favorit / Daftar Transfer, tombol tujuan baru.
class TransferHomeScreen extends StatefulWidget {
  const TransferHomeScreen({super.key});
  @override
  State<TransferHomeScreen> createState() => _TransferHomeScreenState();
}

class _TransferHomeScreenState extends State<TransferHomeScreen> {
  int _tab = 0; // 0 = Favorit, 1 = Daftar Transfer
  String _q = '';

  void _startNew([Contact? c]) {
    context.read<TransferFlow>().start(context.read<DemoStore>(), contact: c);
    context.push('/transfer/form');
  }

  void _startType(TransferType t) {
    if (!t.available) {
      showComingSoon(context, t.label);
      return;
    }
    context.read<TransferFlow>().start(context.read<DemoStore>(), type: t);
    context.push('/transfer/form');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final store = context.watch<DemoStore>();
    final source = _tab == 0 ? store.favorites : store.contacts;
    final q = _q.toLowerCase();
    final list = source.where((c) => q.isEmpty || c.name.toLowerCase().contains(q) || c.number.contains(q)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return Scaffold(
      key: const ValueKey('transfer-home'),
      appBar: JcAppBar(title: 'Transfer', onBack: () => context.pop()),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Container(
              height: 44,
              decoration: cardDeco(p),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _q = v),
                      style: AppText.label.copyWith(color: p.text, fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Temukan Rekening',
                        hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                      ),
                    ),
                  ),
                  Icon(Icons.search_rounded, color: p.primary),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Pilih Jenis Transfer', style: AppText.bodyBold.copyWith(color: p.text)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: TransferTypeGrid(onTap: _startType),
          ),
          Divider(height: 18, thickness: 6, color: p.divider),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: _TabButton(label: 'Favorit', selected: _tab == 0, onTap: () => setState(() => _tab = 0)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TabButton(label: 'Daftar Transfer', selected: _tab == 1, onTap: () => setState(() => _tab = 1)),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, .03), end: Offset.zero).animate(a),
                  child: c,
                ),
              ),
              child: list.isEmpty
                  ? _Empty(key: ValueKey('empty$_tab'), tab: _tab, onNew: _startNew)
                  : _ContactList(key: ValueKey('list$_tab$_q'), contacts: list, showHeader: _tab == 1, onTap: _startNew),
            ),
          ),
          if (list.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: JcButton(label: 'Transfer ke Tujuan Baru', width: 230, onTap: _startNew),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? p.primary : p.surface, width: 1.4),
          boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 240),
          style: AppText.label.copyWith(
            color: selected ? p.primary : p.text,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _ContactList extends StatelessWidget {
  const _ContactList({super.key, required this.contacts, required this.showHeader, required this.onTap});
  final List<Contact> contacts;
  final bool showHeader;
  final void Function(Contact) onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final rows = <Widget>[];
    String? letter;
    for (final (i, c) in contacts.indexed) {
      final l = c.name[0].toUpperCase();
      if (showHeader && l != letter) {
        letter = l;
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 0, 2),
            child: Text(l, style: AppText.label.copyWith(color: p.textMuted)),
          ),
        );
      }
      rows.add(
        StaggerIn(
          index: i,
          offsetY: .15,
          child: _ContactRow(contact: c, showStar: showHeader, onTap: () => onTap(c)),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        if (showHeader)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text('Daftar Transfer', style: AppText.bodyBold.copyWith(color: p.text)),
                ),
                Pressable(
                  onTap: () => showComingSoon(context, 'Atur Daftar Transfer'),
                  child: Text('Atur', style: AppText.labelBold.copyWith(color: p.primary)),
                ),
              ],
            ),
          ),
        ...rows,
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact, required this.showStar, required this.onTap});
  final Contact contact;
  final bool showStar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bank = DemoSeed.bankByCode(contact.bankCode);
    return Pressable(
      scale: .98,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.divider)),
        ),
        child: Row(
          children: [
            InitialsAvatar(contact.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.name, style: AppText.labelBold.copyWith(color: p.text, fontSize: 13)),
                  Text(bank.name, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                  Text(contact.number, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                ],
              ),
            ),
            if (showStar)
              Pressable(
                onTap: () => context.read<DemoStore>().toggleFavorite(contact.id),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (c, a) => ScaleTransition(
                      scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
                      child: c,
                    ),
                    child: AppImage(
                      contact.favorite ? 'assets/images/ic_star_filled.png' : 'assets/images/ic_star_outline.png',
                      key: ValueKey(contact.favorite),
                      width: 20,
                      height: 20,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({super.key, required this.tab, required this.onNew});
  final int tab;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
      children: [
        const AppImage(
          'assets/images/empty_state.png',
          width: 180,
          height: 180,
        ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -6, duration: 1600.ms, curve: Curves.easeInOut),
        const SizedBox(height: 12),
        Text(
          tab == 0 ? 'Anda Belum Memiliki Daftar Favorit' : 'Anda Belum Memiliki Daftar Transfer',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: p.text),
        ),
        const SizedBox(height: 22),
        Center(
          child: JcButton(label: 'Transfer ke Tujuan Baru', width: 230, onTap: onNew),
        ),
      ],
    );
  }
}
