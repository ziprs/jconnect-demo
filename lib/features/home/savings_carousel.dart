import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models.dart';
import '../../motion/odometer.dart';
import '../../motion/pressable.dart';
import '../../motion/tilt_card.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';

/// Carousel kartu tabungan. Nomor, saldo (Odometer), mata, dan nama produk
/// dirender di atas gambar kartu agar bisa berubah setelah transfer.
class SavingsCarousel extends StatefulWidget {
  const SavingsCarousel({super.key});

  /// Saldo terakhir yang ditampilkan per rekening → animasi bergulir dari situ.
  static final Map<String, int> lastShown = {};

  @override
  State<SavingsCarousel> createState() => _SavingsCarouselState();
}

class _SavingsCarouselState extends State<SavingsCarousel> {
  static const cardW = 243.0, cardH = 153.0, gap = 14.0;
  late final ScrollController _sc;

  @override
  void initState() {
    super.initState();
    final store = context.read<DemoStore>();
    final lastId = store.lastTxnId == null ? null : store.txnById(store.lastTxnId!)?.fromAccountId;
    final idx = lastId == null ? 0 : store.accounts.indexWhere((a) => a.id == lastId).clamp(0, 99);
    _sc = ScrollController(initialScrollOffset: idx * (cardW + gap));
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.select<DemoStore, List<Account>>((s) => s.accounts);
    return SizedBox(
      height: cardH + 24,
      child: ListView.separated(
        controller: _sc,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
        physics: const BouncingScrollPhysics(),
        itemCount: accounts.length,
        separatorBuilder: (_, _) => const SizedBox(width: gap),
        itemBuilder: (_, i) => AnimatedBuilder(
          animation: _sc,
          builder: (_, child) {
            // paralaks halus: kartu yang menjauh dari tengah sedikit mengecil
            final offset = _sc.hasClients ? _sc.offset : 0.0;
            final d = ((i * (cardW + gap) - offset) / (cardW + gap)).clamp(-1.0, 1.0);
            return Transform.scale(scale: 1 - d.abs() * .05, child: child);
          },
          child: _SavingsCard(account: accounts[i]),
        ),
      ),
    );
  }
}

class _SavingsCard extends StatelessWidget {
  const _SavingsCard({required this.account});
  final Account account;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final hidden = context.select<DemoStore, bool>((s) => s.isBalanceHidden(account.id));
    final from = SavingsCarousel.lastShown[account.id] ?? 0;
    SavingsCarousel.lastShown[account.id] = account.balance;
    final ink = p.text;
    return TiltCard(
      child: Container(
        width: _SavingsCarouselState.cardW,
        height: _SavingsCarouselState.cardH,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: p.shadow, blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              Positioned.fill(child: AppImage(account.cardAsset, fit: BoxFit.cover)),
              Positioned(
                left: 8,
                bottom: 8,
                right: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.number,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: AppText.body.copyWith(color: ink, fontSize: 15, letterSpacing: 1.6),
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(right: 52),
                      child: Row(
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Odometer(
                                value: account.balance,
                                from: from,
                                hidden: hidden,
                                duration: const Duration(milliseconds: 1400),
                                style: AppText.bodyBold.copyWith(color: ink, fontSize: 15, letterSpacing: .8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Pressable(
                            key: ValueKey('eye-${account.id}'),
                            onTap: () => context.read<DemoStore>().toggleBalanceHidden(account.id),
                            child: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 19, color: ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        account.product,
                        maxLines: 1,
                        style: AppText.labelBold.copyWith(color: ink, fontSize: 11.5, letterSpacing: 1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
