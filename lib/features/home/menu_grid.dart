import 'package:flutter/material.dart';

import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';

class MenuItemData {
  const MenuItemData(this.label, this.asset, {this.key});
  final String label;
  final String asset;
  final Key? key;
}

const homeMenus = <MenuItemData>[
  MenuItemData('Transfer', 'assets/images/menu_transfer.png', key: ValueKey('menu-transfer')),
  MenuItemData('Pulsa', 'assets/images/menu_pulsa.png'),
  MenuItemData('Gaya Hidup', 'assets/images/menu_gaya_hidup.png'),
  MenuItemData('Pendidikan', 'assets/images/menu_pendidikan.png'),
  MenuItemData('Paket Data', 'assets/images/menu_paket_data.png'),
  MenuItemData('Uang\nElektronik', 'assets/images/menu_uang_elektronik.png'),
  MenuItemData('Pajak', 'assets/images/menu_pajak.png'),
  MenuItemData('Lainnya', 'assets/images/menu_lainnya.png'),
];

/// Grid 4×2 menu utama. [onTap] menerima item + kotak global ikon (untuk transisi membesar).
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
          for (final (i, m) in homeMenus.indexed)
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
                        AppImage(m.asset, width: 56, height: 56),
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
