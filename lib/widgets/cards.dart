import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../data/models.dart';
import '../screens/restaurant.dart';
import '../theme.dart';
import 'common.dart';

void openRest(BuildContext c, String id) {
  read(c).selRid = id;
  push(c, const RestaurantScreen());
}

class RestaurantCard extends StatelessWidget {
  final Rest r;
  const RestaurantCard(this.r, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final fav = s.favR.contains(r.id);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, v, w) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 22), child: w)),
      child: GestureDetector(
        onTap: () => openRest(context, r.id),
        child: Container(
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: const Color(0xFF0A3C23).withOpacity(.1), blurRadius: 28, offset: const Offset(0, 12))]),
          child: Column(children: [
            Stack(children: [
              FoodImage(pos: r.pos, height: 170, width: double.infinity, radius: 24),
              Positioned(left: 0, bottom: 14, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: const BoxDecoration(color: Color(0xFF0B3D25), borderRadius: BorderRadius.horizontal(right: Radius.circular(12))), child: Text(r.offer, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)))),
              Positioned(right: 12, bottom: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text('${r.time} min', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: C.ink)))),
              Positioned(right: 10, top: 10, child: GestureDetector(onTap: () => s.toggleFavR(r.id), child: Container(width: 36, height: 36, decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle), child: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? const Color(0xFFFF4D6D) : Colors.white, size: 20)))),
            ]),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(r.cuisine, style: TextStyle(color: context.muted, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text('${r.dist} · ₹${r.cost} for two', style: TextStyle(color: context.muted, fontSize: 12)),
                ])),
                RatingPill(r.rating.toStringAsFixed(1)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class DishCard extends StatelessWidget {
  final Dish dish;
  final bool showRest;
  const DishCard(this.dish, {super.key, this.showRest = false});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final lines = s.cart.where((l) => l.dishId == dish.id).toList();
    final qty = lines.fold<int>(0, (a, l) => a + l.qty);
    final fav = s.favD.contains(dish.id);
    void add() => dish.custom ? showCustomize(context, dish.id) : addDish(context, dish.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          VegDot(dish.nonVeg),
          const SizedBox(height: 6),
          Text(dish.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          if (showRest) GestureDetector(onTap: () => openRest(context, dish.rid), child: Padding(padding: const EdgeInsets.only(top: 2), child: Text('${s.rest(dish.rid).name} ›', style: const TextStyle(color: C.greenDark, fontSize: 11, fontWeight: FontWeight.w700)))),
          const SizedBox(height: 4),
          Row(children: [const Icon(Icons.star_rounded, color: C.greenDark, size: 14), Text(' ${dish.rating} ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)), Text('(120+)', style: TextStyle(fontSize: 11, color: context.muted))]),
          const SizedBox(height: 4),
          Text('₹${dish.price}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 4),
          Text(dish.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.muted, fontSize: 12, height: 1.35)),
          const SizedBox(height: 6),
          Row(children: [
            if (dish.custom) Text('Customisable', style: TextStyle(color: context.muted, fontSize: 11)),
            const Spacer(),
          ]),
        ])),
        const SizedBox(width: 14),
        SizedBox(
          width: 118,
          height: 132,
          child: Stack(children: [
            Positioned(top: 0, left: 0, right: 0, child: FoodImage(pos: dish.pos, width: 118, height: 112, radius: 18)),
            Positioned(right: 4, top: 4, child: GestureDetector(onTap: () => s.toggleFavD(dish.id), child: Container(width: 28, height: 28, decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle), child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 16, color: fav ? const Color(0xFFFF4D6D) : Colors.white)))),
            Positioned(left: 12, right: 12, bottom: 0, child: qty > 0 ? _Counter(qty: qty, onMinus: () => s.changeQty(lines.last.id, -1), onPlus: () => dish.custom ? showCustomize(context, dish.id) : s.changeQty(lines.last.id, 1)) : GestureDetector(onTap: add, child: Container(height: 34, decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: C.green, width: 1.4), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.1), blurRadius: 8)]), child: const Center(child: Text('ADD +', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800, fontSize: 13)))))),
          ]),
        ),
      ]),
    );
  }
}

class _Counter extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus, onPlus;
  const _Counter({required this.qty, required this.onMinus, required this.onPlus});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: .7, end: 1),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        builder: (_, v, w) => Transform.scale(scale: v, child: w),
        child: Container(height: 34, decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34), onPressed: onMinus, icon: const Icon(Icons.remove, color: Colors.white, size: 17)),
          Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34), onPressed: onPlus, icon: const Icon(Icons.add, color: Colors.white, size: 17)),
        ])),
      );
}

class QtyCounter extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus, onPlus;
  const QtyCounter({super.key, required this.qty, required this.onMinus, required this.onPlus});
  @override
  Widget build(BuildContext context) => Container(
        height: 34,
        decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF9FDCB9))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 32), onPressed: onMinus, icon: const Icon(Icons.remove, color: C.greenDark, size: 17)),
          SizedBox(width: 22, child: Center(child: Text('$qty', style: const TextStyle(color: C.greenDark, fontWeight: FontWeight.w800)))),
          IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 32), onPressed: onPlus, icon: const Icon(Icons.add, color: C.greenDark, size: 17)),
        ]),
      );
}

Future<void> showCustomize(BuildContext context, String dishId, {String? lineId}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CustomizeSheet(dishId: dishId, lineId: lineId, parent: context),
  );
}

class _CustomizeSheet extends StatefulWidget {
  final String dishId;
  final String? lineId;
  final BuildContext parent;
  const _CustomizeSheet({required this.dishId, this.lineId, required this.parent});
  @override
  State<_CustomizeSheet> createState() => _CustomizeSheetState();
}

class _CustomizeSheetState extends State<_CustomizeSheet> {
  String size = 'Half';
  List<String> extras = [];
  int qty = 1;
  @override
  void initState() {
    super.initState();
    if (widget.lineId != null) {
      final l = read(widget.parent).cart.firstWhere((x) => x.id == widget.lineId);
      size = l.size ?? 'Half';
      extras = [...l.extras];
      qty = l.qty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = read(widget.parent);
    final d = s.dish(widget.dishId);
    final unit = (size == 'Half' ? d.price : d.fullPrice) + extras.fold<int>(0, (a, e) => a + (demoExtras[e] ?? 0));
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(color: context.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: context.line, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 14),
          Row(children: [VegDot(d.nonVeg), const SizedBox(width: 10), Expanded(child: Text(d.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))]),
          const SizedBox(height: 10),
          const Text('CHOOSE A SIZE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
          for (final o in [['Half', d.price], ['Full', d.fullPrice]])
            RadioListTile<String>(contentPadding: EdgeInsets.zero, activeColor: C.green, value: o[0] as String, groupValue: size, onChanged: (v) => setState(() => size = v!), title: Text(o[0] as String, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('₹${o[1]}')),
          const SizedBox(height: 4),
          const Text('ADD EXTRAS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
          for (final e in demoExtras.entries)
            CheckboxListTile(contentPadding: EdgeInsets.zero, activeColor: C.green, value: extras.contains(e.key), onChanged: (v) => setState(() => v! ? extras.add(e.key) : extras.remove(e.key)), title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('+ ₹${e.value}')),
          const SizedBox(height: 10),
          Row(children: [
            QtyCounter(qty: qty, onMinus: () => setState(() => qty = qty > 1 ? qty - 1 : 1), onPlus: () => setState(() => qty++)),
            const SizedBox(width: 14),
            Expanded(child: GreenButton('${widget.lineId != null ? 'Update item' : 'Add item'} · ₹${unit * qty}', onTap: () async {
              Navigator.pop(context);
              if (widget.lineId != null) {
                s.updateLine(widget.lineId!, size, extras, qty);
              } else {
                await addDish(widget.parent, d.id, size: size, extras: extras, qty: qty);
              }
            })),
          ]),
        ]),
      ),
    );
  }
}
