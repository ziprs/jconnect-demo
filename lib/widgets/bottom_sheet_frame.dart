import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/text.dart';

/// Bottom sheet gaya Figma: sudut atas membulat, pegangan abu, judul tebal.
Future<T?> showJcSheet<T>(BuildContext context, {String? title, required WidgetBuilder builder, bool scrollable = false}) {
  final p = context.pal;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.surface,
    barrierColor: p.scrim,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    sheetAnimationStyle: const AnimationStyle(duration: Duration(milliseconds: 380), reverseDuration: Duration(milliseconds: 240)),
    builder: (ctx) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(color: p.border, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                child: Text(title, style: AppText.h2.copyWith(color: p.textBody)),
              ),
            Flexible(child: builder(ctx)),
            const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
}
