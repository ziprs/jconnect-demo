import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/menu_ids.dart';
import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/page_transitions.dart';
import '../../widgets/toast.dart';
import '../menu/menu_catalog.dart';

/// "Menu Utama" (tombol Lainnya di grid Beranda): menu Beranda pilihan (bisa diubah, maks 8),
/// pencarian, tampilan grid ↔ daftar, semua menu per kategori.
class MenuUtamaScreen extends StatefulWidget {
  const MenuUtamaScreen({super.key});
  @override
  State<MenuUtamaScreen> createState() => _MenuUtamaScreenState();
}

class _MenuUtamaScreenState extends State<MenuUtamaScreen> {
  String _q = '';
  bool _list = false;
  List<String>? _edit; // salinan kerja saat mode Ubah

  void _open(MenuDef d) {
    if (d.route == null) {
      showComingSoon(context, d.label);
      return;
    }
    RevealOrigin.rect = null; // jangan tumbuh dari ikon Beranda lama
    context.push(d.route!);
  }

  void _toggleEdit() {
    final s = context.read<DemoStore>();
    if (_edit == null) {
      setState(() => _edit = List.of(s.homeMenuIds));
      return;
    }
    s.setHomeMenus(_edit!);
    setState(() => _edit = null);
    showToast(context, 'Menu Beranda disimpan', icon: Icons.check_circle_rounded);
  }

  void _pick(String id) {
    final e = _edit!;
    setState(() {
      if (e.contains(id)) {
        e.remove(id);
      } else if (e.length >= maxHomeMenus) {
        showToast(context, 'Maksimal $maxHomeMenus menu di Beranda', icon: Icons.info_outline_rounded);
      } else {
        e.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final home = _edit ?? context.watch<DemoStore>().homeMenuIds;
    final q = _q.toLowerCase();
    final cats = [
      for (final c in menuCategories)
        (
          c,
          [
            for (final id in c.ids)
              if (menuById[id]!.label.toLowerCase().contains(q)) menuById[id]!,
          ],
        ),
    ].where((e) => e.$2.isNotEmpty).toList();
    var n = 0;
    return Scaffold(
      appBar: JcAppBar(
        title: 'Menu Utama',
        sideWidth: 100,
        trailing: Center(
          child: Pressable(
            key: const ValueKey('menu-ubah'),
            onTap: _toggleEdit,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: _edit == null ? Colors.transparent : p.primary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.primary, width: 1.4),
              ),
              child: Text(
                _edit == null ? 'Ubah' : 'Simpan',
                style: AppText.labelBold.copyWith(color: _edit == null ? p.primary : p.onPrimary),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'Sesuaikan pilihan Anda sampai dengan $maxHomeMenus menu yang akan tampil diberanda Anda.',
            style: AppText.label.copyWith(color: p.textBody),
          ),
          const SizedBox(height: 12),
          _Grid(
            children: [
              for (final id in home)
                _Tile(
                  key: ValueKey('home-pick-$id'),
                  def: menuById[id]!,
                  badge: _edit == null ? null : _Badge.remove,
                  onTap: () => _edit == null ? _open(menuById[id]!) : _pick(id),
                ),
              if (_edit != null)
                for (var i = home.length; i < maxHomeMenus; i++) const _EmptySlot(),
            ],
          ),
          if (_edit != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${home.length}/$maxHomeMenus dipilih · ketuk ⊕ untuk menambah, ⊖ untuk melepas',
                style: AppText.caption.copyWith(color: p.textMuted),
              ),
            ).animate().fadeIn(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('menu-search'),
                          onChanged: (v) => setState(() => _q = v),
                          style: AppText.label.copyWith(color: p.text, fontSize: 13),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'Temukan Menu',
                            hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                          ),
                        ),
                      ),
                      Icon(Icons.search_rounded, color: p.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Pressable(
                key: const ValueKey('menu-view-toggle'),
                onTap: () => setState(() => _list = !_list),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: Icon(_list ? Icons.grid_view_rounded : Icons.format_list_bulleted_rounded, color: p.primary),
                ),
              ),
            ],
          ),
          for (final (c, items) in cats)
            Container(
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .06), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(c.title, style: AppText.title.copyWith(color: p.text)),
                  const SizedBox(height: 10),
                  if (_list)
                    for (final (i, d) in items.indexed) _ListRow(def: d, last: i == items.length - 1, onTap: () => _open(d))
                  else
                    _Grid(
                      children: [
                        for (final d in items)
                          StaggerIn(
                            index: n++,
                            delayStep: const Duration(milliseconds: 16),
                            offsetY: .12,
                            child: _Tile(
                              key: ValueKey('menu-${d.label}'),
                              def: d,
                              badge: _edit == null ? null : (home.contains(d.id) ? _Badge.selected : _Badge.add),
                              onTap: () => _edit == null ? _open(d) : _pick(d.id),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),
        ],
      ),
    );
  }
}

enum _Badge { add, remove, selected }

class _Grid extends StatelessWidget {
  const _Grid({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) =>
      Wrap(runSpacing: 10, children: [for (final c in children) FractionallySizedBox(widthFactor: .25, child: c)]);
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.def, required this.onTap, this.badge});
  final MenuDef def;
  final VoidCallback onTap;
  final _Badge? badge;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      scale: .92,
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Opacity(opacity: badge == _Badge.selected ? .45 : 1, child: MenuIcon(def, size: 54)),
              if (badge != null)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: switch (badge!) {
                        _Badge.add => p.primary,
                        _Badge.remove => p.danger,
                        _Badge.selected => p.textMuted,
                      },
                      border: Border.all(color: p.surface, width: 2),
                    ),
                    child: Icon(
                      switch (badge!) {
                        _Badge.add => Icons.add_rounded,
                        _Badge.remove => Icons.remove_rounded,
                        _Badge.selected => Icons.check_rounded,
                      },
                      size: 14,
                      color: p.onPrimary,
                    ),
                  ).animate().scale(duration: 220.ms, curve: Curves.easeOutBack),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 30,
            child: Text(
              def.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppText.label.copyWith(color: p.text, fontSize: 11, fontWeight: FontWeight.w600, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: p.border, width: 1.5),
          ),
          child: Icon(Icons.add_rounded, color: p.border),
        ),
        const SizedBox(height: 36),
      ],
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.def, required this.last, required this.onTap});
  final MenuDef def;
  final bool last;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      key: ValueKey('menu-${def.label}'),
      scale: .98,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: p.divider)),
        ),
        child: Row(
          children: [
            MenuIcon(def, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Text(def.label, style: AppText.label.copyWith(color: p.text, fontSize: 13.5)),
            ),
            if (def.route == null)
              Text('Segera', style: AppText.caption.copyWith(color: p.textMuted))
            else
              Icon(Icons.chevron_right_rounded, color: p.textMuted),
          ],
        ),
      ),
    );
  }
}
