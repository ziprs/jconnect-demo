import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../state/demo_store.dart';
import '../../widgets/bottom_sheet_frame.dart';
import 'transfer_widgets.dart';

/// Sheet "Pilih Rekening Sumber" → mengembalikan id rekening.
Future<String?> showSourceAccountSheet(BuildContext context, {required String selectedId}) {
  final accounts = context.read<DemoStore>().accounts;
  return showJcSheet<String>(
    context,
    title: 'Pilih Rekening Sumber',
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      children: [
        for (final (i, a) in accounts.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SourceAccountTile(
              account: a,
              selected: a.id == selectedId,
              onTap: () => Navigator.of(ctx).pop(a.id),
            ).animate(delay: (80 * i).ms).fadeIn().slideY(begin: .3, end: 0, curve: Curves.easeOutCubic),
          ),
      ],
    ),
  );
}
