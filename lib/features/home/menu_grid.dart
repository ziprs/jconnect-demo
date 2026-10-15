import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../theme/app_palette.dart';
import '../../state/demo_store.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../menu/menu_catalog.dart';

class MenuItemData {
  const MenuItemData(this.id, this.label, {this.def, this.key});
  final String id;
  final String label;

  /// null = tombol "Lainnya".
  final MenuDef? def;
  final Key? key;
}

/// Menu Beranda: pilihan pengunjung (DemoStore.homeMenuIds) + "Lainnya" selalu terakhir.
List<MenuItemData> homeMenusOf(List<String> ids) => [
  for (final id in ids)
    if (menuById[id] case final d?)
      MenuItemData(id, d.homeLabel ?? d.label, def: d, key: id == 'transfer' ? const ValueKey('menu-transfer') : ValueKey('home-$id')),
  const MenuItemData('lainnya', 'Lainnya'),
];

/// Grid menu Beranda (4 kolom). [onTap] menerima item + kotak global ikon (untuk transisi membesar).
class MenuGrid extends StatelessWidget {
  const MenuGrid({super.key, required this.onTap});
  final void Function(MenuItemData item, Rect iconRect) onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 10, 17, 6),
      child: Wrap(
        runSpacing: 8,
        children: [
          for (final (i, m) in homeMenusOf(context.watch<DemoStore>().homeMenuIds).indexed)
            FractionallySizedBox(
              widthFactor: .25,
              child: StaggerIn(
                index: i,
                baseDelay: const Duration(milliseconds: 300),
                child: Builder(
                  builder: (ctx) => Pressable(
                    key: m.key,
                    scale: .9,
                    onTap: () {
                      final box = ctx.findRenderObject() as RenderBox?;
                      final rect = box == null ? Rect.zero : box.localToGlobal(Offset.zero) & box.size;
                      onTap(m, rect);
                    },
                    child: Column(
                      children: [
                        m.def == null
                            ? const AppImage('assets/images/menu_lainnya.png', width: 56, height: 56)
                            : MenuIcon(m.def!, size: 56),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 34,
                          child: Text(
                            m.label,
                            textAlign: TextAlign.center,
                            style: AppText.label.copyWith(color: p.text, fontSize: 11.5, height: 1.3),
                          ),
                        ),
                      ],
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
