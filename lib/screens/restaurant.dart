import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/logic.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'checkout.dart';
import 'shell.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key});
  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  bool vegOnly = false, showQ = false;
  String cat = 'Recommended', q = '';
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final r = s.rest(s.selRid);
    final all = s.dishes.where((d) => d.rid == r.id).toList();
    final cats = ['Recommended', ...{for (final d in all) d.cat}];
    final list = all.where((d) => (!vegOnly || !d.nonVeg) && (q.isNotEmpty ? matches(q, [d.name, d.desc, d.cat]) : cat == 'Recommended' ? d.rec : d.cat == cat)).toList();
    final fav = s.favR.contains(r.id);
    return Scaffold(
      body: Stack(children: [
        ListView(padding: const EdgeInsets.only(bottom: 110), children: [
          Stack(children: [
            FoodImage(pos: r.pos, width: double.infinity, height: 230),
            Container(height: 230, decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black54, Colors.transparent]))),
            Positioned(
              top: MediaQuery.of(context).padding.top + 8, left: 14, right: 14,
              child: Row(children: [
                RoundIcon(Icons.arrow_back_ios_new_rounded, onTap: () => pop(context), bg: Colors.black38),
                const Spacer(),
                RoundIcon(Icons.share_outlined, bg: Colors.black38, onTap: () {
                  Clipboard.setData(ClipboardData(text: 'https://foodzy.app/r/${r.id}'));
                  toast('Restaurant link copied');
                }),
                const SizedBox(width: 8),
                RoundIcon(fav ? Icons.favorite : Icons.favorite_border, bg: Colors.black38, fg: fav ? const Color(0xFFFF4D6D) : Colors.white, onTap: () => s.toggleFavR(r.id)),
              ]),
            ),
          ]),
          Transform.translate(
            offset: const Offset(0, -22),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.8)),
                    const SizedBox(height: 4),
                    Text(r.cuisine.replaceAll(', ', ' · '), style: TextStyle(color: context.muted)),
                    Text('${r.area} · ${r.dist}', style: TextStyle(color: context.muted, fontSize: 12)),
                  ])),
                  Column(children: [RatingPill(r.rating.toStringAsFixed(1)), const SizedBox(height: 3), Text('2.8K ratings', style: TextStyle(color: context.muted, fontSize: 10))]),
                ]),
                const SizedBox(height: 12),
                Row(children: [const Icon(Icons.access_time, size: 16), const SizedBox(width: 5), Text('${r.time}–${r.time + 5} min', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), const SizedBox(width: 12), Text('₹${r.cost} for two', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))]),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => push(context, const CouponsScreen()),
                  child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF9FDCB9))), child: Row(children: [const Icon(Icons.local_offer_outlined, color: C.greenDark), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.offer, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)), Text(r.code.isNotEmpty ? 'Use code ${r.code}' : 'Applied at checkout', style: TextStyle(color: context.muted, fontSize: 11))])), const Icon(Icons.chevron_right)])),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  const Text('Veg only', style: TextStyle(fontWeight: FontWeight.w700)),
                  Switch(value: vegOnly, activeColor: C.green, onChanged: (v) => setState(() => vegOnly = v)),
                  const Spacer(),
                  TextButton.icon(onPressed: () => setState(() { showQ = !showQ; q = ''; }), icon: const Icon(Icons.search, size: 18, color: C.greenDark), label: const Text('Search menu', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w700))),
                ]),
                if (showQ) Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: context.soft, borderRadius: BorderRadius.circular(14)), child: TextField(autofocus: true, onChanged: (v) => setState(() => q = v), decoration: InputDecoration(border: InputBorder.none, hintText: 'Search in ${r.name}', icon: const Icon(Icons.search, size: 18)))),
                SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: [for (final c in cats) Padding(padding: const EdgeInsets.only(right: 8), child: PillChip(c, selected: cat == c && q.isEmpty, onTap: () => setState(() { cat = c; q = ''; })))])),
                const SizedBox(height: 14),
                Text('${q.isNotEmpty ? 'Search results' : cat}  ·  ${list.length} item${list.length == 1 ? '' : 's'}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                if (list.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('No dishes found${vegOnly ? ' in veg only mode' : ''}.', style: TextStyle(color: context.muted)))),
                for (final d in list) DishCard(d),
              ]),
            ),
          ),
        ]),
        if (s.cartCount > 0)
          Positioned(left: 14, right: 14, bottom: 16 + MediaQuery.of(context).padding.bottom, child: CartBar(count: s.cartCount, amount: s.bill.items, onTap: () => push(context, const CartScreen()))),
      ]),
    );
  }
}
