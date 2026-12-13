import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/demo_data.dart';
import '../data/logic.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'account.dart';

// ------------------------------------------------------------------ CART
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool customTip = false;
  late final noteC = TextEditingController(text: read(context).note);
  @override
  void dispose() {
    noteC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    if (s.cart.isEmpty) {
      return InnerPage(title: 'Your cart', eyebrow: 'REVIEW YOUR ORDER', children: [EmptyState(icon: Icons.shopping_cart_outlined, title: 'Your cart is empty', text: 'Good food is always cooking nearby. Add something delicious!', action: 'Browse restaurants', onAction: () => pop(context))]);
    }
    final b = s.bill;
    final r = s.rest(s.dish(s.cart.first.dishId).rid);
    return InnerPage(
      title: 'Your cart', eyebrow: 'REVIEW YOUR ORDER',
      bottom: _PayBar(label: 'TO PAY', amount: b.total, button: 'Proceed to Pay', onTap: () => push(context, const PaymentScreen())),
      children: [
        AppCard(child: Row(children: [FoodImage(pos: r.pos, width: 46, height: 46, radius: 12), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.name, style: const TextStyle(fontWeight: FontWeight.w800)), Text('${r.area}, Bengaluru', style: TextStyle(color: context.muted, fontSize: 12))])])),
        AppCard(child: Column(children: [
          for (final l in s.cart)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                VegDot(s.dish(l.dishId).nonVeg),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.dish(l.dishId).name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text([if (l.size != null) l.size!, ...l.extras].join(' · ').isEmpty ? 'Regular' : [if (l.size != null) l.size!, ...l.extras].join(' · '), style: TextStyle(color: context.muted, fontSize: 11)),
                  if (s.dish(l.dishId).custom) GestureDetector(onTap: () => showCustomize(context, l.dishId, lineId: l.id), child: const Padding(padding: EdgeInsets.only(top: 4), child: Text('Edit', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800, fontSize: 12)))),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [QtyCounter(qty: l.qty, onMinus: () => s.changeQty(l.id, -1), onPlus: () => s.changeQty(l.id, 1)), const SizedBox(height: 6), Text('₹${unitPrice(l, s.dish(l.dishId)) * l.qty}', style: const TextStyle(fontWeight: FontWeight.w800))]),
              ]),
            ),
          const Divider(),
          GestureDetector(onTap: () => pop(context), child: const Padding(padding: EdgeInsets.all(6), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add, color: C.greenDark, size: 18), Text(' Add more items', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800))]))),
        ])),
        AppCard(child: Row(children: [const Icon(Icons.edit_outlined, color: C.muted, size: 20), const SizedBox(width: 10), Expanded(child: TextField(onChanged: s.setNote, controller: noteC, decoration: const InputDecoration(border: InputBorder.none, hintText: 'Add cooking instructions', isDense: true)))])),
        if (s.coupon != null && b.couponOk)
          AppCard(color: context.tintBg, border: Border.all(color: const Color(0xFF9FDCB9), width: 1.5), child: Row(children: [const Icon(Icons.local_offer_outlined, color: C.greenDark), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${s.coupon} applied', style: const TextStyle(fontWeight: FontWeight.w800, color: C.greenMid)), Text(b.discount > 0 ? 'You saved ₹${b.discount}' : 'Delivery is free', style: TextStyle(color: context.muted, fontSize: 12))])), IconButton(onPressed: s.removeCoupon, icon: const Icon(Icons.close, color: C.red, size: 18))]))
        else
          AppCard(onTap: () => push(context, const CouponsScreen()), child: Row(children: [const Icon(Icons.local_offer_outlined, color: C.greenDark), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Apply a coupon', style: TextStyle(fontWeight: FontWeight.w800)), Text(s.coupon != null && b.couponMsg.isNotEmpty ? b.couponMsg : 'Save more with available offers', style: TextStyle(color: s.coupon != null && b.couponMsg.isNotEmpty ? C.red : context.muted, fontSize: 12))])), const Icon(Icons.chevron_right)])),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Tip your delivery partner', style: TextStyle(fontWeight: FontWeight.w800)),
          Text('Thank your rider for delivering safely.', style: TextStyle(color: context.muted, fontSize: 12)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [for (final t in [10, 20, 30]) PillChip('₹$t', selected: s.tip == t && !customTip, onTap: () { setState(() => customTip = false); s.setTip(s.tip == t ? 0 : t); }), PillChip('Custom', selected: customTip, onTap: () { setState(() => customTip = !customTip); if (!customTip) s.setTip(0); })]),
          if (customTip) Padding(padding: const EdgeInsets.only(top: 10), child: TextField(keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)], onChanged: (v) => s.setTip(int.tryParse(v) ?? 0), decoration: InputDecoration(hintText: 'Enter amount in ₹', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
        ])),
        BillCard(b),
        AppCard(child: Row(children: [const Icon(Icons.location_on_outlined, color: C.greenDark), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Deliver to ${s.addr.label}', style: const TextStyle(fontWeight: FontWeight.w800)), Text(s.addr.line, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.muted, fontSize: 12))])), TextButton(onPressed: () => push(context, const AddressesScreen(selectMode: true)), child: const Text('Change', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800)))])),
      ],
    );
  }
}

class _PayBar extends StatelessWidget {
  final String label, button;
  final int amount;
  final VoidCallback? onTap;
  const _PayBar({required this.label, required this.amount, required this.button, this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(color: context.card, boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 20, offset: const Offset(0, -6))]),
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: TextStyle(color: context.muted, fontSize: 10, fontWeight: FontWeight.w700)), Text('₹$amount', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))]),
          const SizedBox(width: 20),
          Expanded(child: GreenButton(button, onTap: onTap, icon: Icons.arrow_forward_rounded)),
        ]),
      );
}

// --------------------------------------------------------------- COUPONS
class CouponsScreen extends StatefulWidget {
  const CouponsScreen({super.key});
  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> {
  final _c = TextEditingController();
  String? err;
  void _apply(String code) {
    final e = read(context).applyCoupon(code.trim().toUpperCase());
    setState(() => err = e);
    if (e == null) _c.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final b = s.bill;
    return InnerPage(
      title: 'Coupons & offers', eyebrow: 'SAVE MORE',
      children: [
        Row(children: [
          Expanded(child: TextField(controller: _c, textCapitalization: TextCapitalization.characters, onChanged: (_) => setState(() => err = null), onSubmitted: _apply, decoration: InputDecoration(hintText: 'Enter coupon code', isDense: true, contentPadding: const EdgeInsets.all(14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))))),
          const SizedBox(width: 10),
          SizedBox(width: 100, child: GreenButton('Apply', small: true, onTap: () => _c.text.trim().isEmpty ? setState(() => err = 'Enter a coupon code') : _apply(_c.text))),
        ]),
        ErrText(err),
        const SectionTitle('Best offers for you'),
        for (final c in s.repo.coupons())
          Builder(builder: (_) {
            final on = s.coupon == c.code;
            final need = max(0, c.min - b.items);
            return AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF9FDCB9))), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.local_offer_outlined, size: 14, color: C.greenDark), const SizedBox(width: 6), Text(c.code, style: const TextStyle(fontWeight: FontWeight.w800, color: C.greenMid))])),
                const SizedBox(height: 10),
                Text(c.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                Text(c.desc, style: TextStyle(color: context.muted, fontSize: 12)),
                if (s.cart.isNotEmpty && need > 0) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Add ₹$need more to unlock', style: const TextStyle(color: Color(0xFFD9822B), fontWeight: FontWeight.w700, fontSize: 12))),
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerRight, child: SizedBox(width: on ? 190 : 110, child: GreenButton(on ? 'APPLIED ✓ · REMOVE' : 'APPLY', small: true, secondary: on, onTap: () => on ? s.removeCoupon() : _apply(c.code)))),
              ]),
            );
          }),
      ],
    );
  }
}

// -------------------------------------------------------------- PAYMENT
class PaymentScreen extends StatefulWidget {
  final bool manage;
  const PaymentScreen({super.key, this.manage = false});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late String method = read(context).defMethod;
  final upi = TextEditingController(), cardNum = TextEditingController(), exp = TextEditingController(), cvv = TextEditingController();
  String sub = '';
  String? err;
  static const groups = [['UPI', 'Google Pay', 'PhonePe', 'Paytm', 'Enter UPI ID'], ['MORE WAYS TO PAY', 'Credit / Debit Card', 'Net Banking', 'Wallets', 'Cash on Delivery']];
  static const subs = {'Net Banking': ['HDFC Bank', 'SBI', 'ICICI Bank', 'Axis Bank'], 'Wallets': ['Paytm Wallet', 'PhonePe Wallet', 'Amazon Pay']};

  void _pay() {
    final s = read(context);
    var label = method;
    if (method == 'Enter UPI ID') {
      if (!RegExp(r'^[\w.\-]{2,}@[a-z]{2,}$', caseSensitive: false).hasMatch(upi.text)) return setState(() => err = 'Enter a valid UPI ID like name@okhdfc');
      label = 'UPI · ${upi.text}';
    }
    if (method == 'Credit / Debit Card') {
      final n = cardNum.text.replaceAll(' ', '');
      if (n.length != 16) return setState(() => err = 'Enter a valid 16-digit card number');
      if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(exp.text)) return setState(() => err = 'Enter expiry as MM/YY');
      if (cvv.text.length != 3) return setState(() => err = 'Enter the 3-digit CVV');
      label = 'Card ending ${n.substring(12)}';
    }
    if (subs.containsKey(method)) {
      if (sub.isEmpty) return setState(() => err = 'Choose a ${method == 'Wallets' ? 'wallet' : 'bank'}');
      label = sub;
    }
    if (widget.manage) {
      s.setDefMethod(method);
      toast('$method saved as preferred');
      pop(context);
      return;
    }
    s.placeOrder(label);
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ProcessingScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final total = s.bill.total;
    return InnerPage(
      title: 'Payment', eyebrow: 'SECURE CHECKOUT',
      bottom: Container(padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom), color: context.card, child: GreenButton(widget.manage ? 'Save preferred method' : method == 'Cash on Delivery' ? 'Place order · ₹$total' : 'Pay ₹$total securely', onTap: _pay)),
      children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.verified_user_outlined, color: C.greenDark, size: 18), SizedBox(width: 8), Text('100% secure payments', style: TextStyle(color: C.greenMid, fontWeight: FontWeight.w700, fontSize: 12))])),
        const SizedBox(height: 12),
        if (!widget.manage) AppCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Amount to pay', style: TextStyle(color: context.muted)), Text('₹$total', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))])),
        if (widget.manage) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('Choose your preferred way to pay. You can change it at checkout.', style: TextStyle(color: context.muted, fontSize: 12))),
        for (final g in groups)
          AppCard(padding: const EdgeInsets.symmetric(vertical: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 4), child: Text(g[0], style: TextStyle(color: context.muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1))),
            for (final x in g.skip(1)) ...[
              RadioListTile<String>(
                value: x, groupValue: method, activeColor: C.green,
                onChanged: (v) => setState(() { method = v!; err = null; sub = ''; }),
                secondary: CircleAvatar(radius: 16, backgroundColor: context.tintBg, child: Text(x[0], style: const TextStyle(color: C.greenMid, fontWeight: FontWeight.w800))),
                title: Text(x, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              if (method == x && x == 'Enter UPI ID') Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 10), child: TextField(controller: upi, onChanged: (_) => setState(() => err = null), decoration: InputDecoration(hintText: 'yourname@bank', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
              if (method == x && x == 'Credit / Debit Card')
                Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 10), child: Column(children: [
                  TextField(controller: cardNum, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16), _CardFmt()], decoration: InputDecoration(hintText: 'Card number', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: exp, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4), _ExpFmt()], decoration: InputDecoration(hintText: 'MM/YY', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: cvv, obscureText: true, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)], decoration: InputDecoration(hintText: 'CVV', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
                  ]),
                ])),
              if (method == x && subs.containsKey(x)) Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 10), child: Wrap(spacing: 8, runSpacing: 8, children: [for (final b in subs[x]!) PillChip(b, selected: sub == b, onTap: () => setState(() { sub = b; err = null; }))])),
            ],
          ])),
        ErrText(err),
      ],
    );
  }
}

class _CardFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll(' ', '');
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(d[i]);
    }
    return TextEditingValue(text: b.toString(), selection: TextSelection.collapsed(offset: b.length));
  }
}

class _ExpFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll('/', '');
    final t = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

// ----------------------------------------------------------- PROCESSING
class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key});
  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SuccessScreen()));
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Scaffold(
          body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(alignment: Alignment.center, children: [const SizedBox(width: 90, height: 90, child: CircularProgressIndicator(strokeWidth: 5, color: C.green, backgroundColor: C.tint)), const Icon(Icons.credit_card, color: C.greenDark, size: 28)]),
            const SizedBox(height: 26),
            const Text('Processing your payment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text("Please don't press back or close the app", style: TextStyle(color: context.muted)),
            const SizedBox(height: 16),
            const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.verified_user_outlined, color: C.greenDark, size: 16), Text(' Secured by your bank', style: TextStyle(color: C.greenMid, fontWeight: FontWeight.w700, fontSize: 12))]),
          ])),
        ),
      );
}

// -------------------------------------------------------------- SUCCESS
class Confetti extends StatefulWidget {
  const Confetti({super.key});
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const cols = [C.green, C.yellow, Color(0xFFFF7A59), Color(0xFF5CC88A), Color(0xFF7C4DFF), Color(0xFF29B6F6)];
    return IgnorePointer(
      child: LayoutBuilder(builder: (_, box) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Stack(children: [
          for (var i = 0; i < 28; i++)
            Positioned(
              left: (i * 37 % 100) / 100 * box.maxWidth + sin((_c.value + i) * 6) * 14,
              top: -20 + ((_c.value + (i % 9) * .11) % 1) * (box.maxHeight + 40),
              child: Transform.rotate(angle: _c.value * 12 + i, child: Container(width: 6.0 + (i % 3) * 3, height: 9.0 + (i % 4) * 3, decoration: BoxDecoration(color: cols[i % 6], borderRadius: BorderRadius.circular(2)))),
            ),
        ]),
      )),
    );
  }
}

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final o = s.curOrder;
    final r = o == null ? null : s.rest(o.rid);
    return Scaffold(
      body: Stack(children: [
        Padding(
          padding: const EdgeInsets.all(26),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 800), curve: Curves.elasticOut, builder: (_, v, w) => Transform.scale(scale: v, child: w), child: Container(width: 100, height: 100, decoration: BoxDecoration(gradient: buttonGradient, shape: BoxShape.circle, boxShadow: [BoxShadow(color: C.green.withOpacity(.3), blurRadius: 0, spreadRadius: 14)]), child: const Icon(Icons.check, color: Colors.white, size: 52))),
            const SizedBox(height: 30),
            const Text('ORDER CONFIRMED', style: TextStyle(color: C.greenDark, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
            const SizedBox(height: 8),
            const Text('Your food is on\nits way!', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.1, letterSpacing: -1)),
            const SizedBox(height: 8),
            Text('${r?.name ?? 'The restaurant'} has accepted your order.', style: TextStyle(color: context.muted)),
            const SizedBox(height: 22),
            Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(18)), child: Column(children: [Text('ESTIMATED DELIVERY', style: TextStyle(color: context.muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)), Text(r == null ? '24–29 min' : '${r.time}–${r.time + 5} min', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: C.greenMid)), Text('Order ID · ${o?.id}', style: TextStyle(color: context.muted, fontSize: 12))])),
            const SizedBox(height: 22),
            GreenButton('Track your order', onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const TrackingScreen()))),
            TextButton(onPressed: () => popToRoot(context), child: const Text('Back to home', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800))),
          ]),
        ),
        const Positioned.fill(child: Confetti()),
      ]),
    );
  }
}

// ------------------------------------------------------------- TRACKING
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final o = s.curOrder;
    if (o == null) return InnerPage(title: 'Your orders', children: [EmptyState(icon: Icons.receipt_long_outlined, title: 'No active order', text: 'Place an order to track it live here.', action: 'Order now', onAction: () => popToRoot(context))]);
    final r = s.rest(o.rid);
    final done = o.stage >= 4;
    final left = stageEta[o.stage];
    return Scaffold(
      body: Column(children: [
        SizedBox(
          height: 270,
          child: Stack(children: [
            Positioned.fill(child: Container(color: C.tint, child: CustomPaint(painter: _RoutePainter(o.stage / 4)))),
            Positioned(top: MediaQuery.of(context).padding.top + 8, left: 14, child: RoundIcon(Icons.arrow_back_ios_new_rounded, bg: Colors.black38, onTap: () => popToRoot(context))),
          ]),
        ),
        Expanded(
          child: Container(
            transform: Matrix4.translationValues(0, -26, 0),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
            child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(done ? 'ORDER STATUS' : 'ARRIVING IN', style: TextStyle(color: context.muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)), Text(done ? 'Delivered' : '$left minutes', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -1)), Text(done ? 'Delivered at ${fmtTime(o.placedAt.add(const Duration(minutes: 32)))}' : '${r.name} · ETA ${fmtTime(DateTime.now().add(Duration(minutes: left)))}', style: TextStyle(color: context.muted, fontSize: 12))])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: done ? C.tint : const Color(0xFFFDECEA), borderRadius: BorderRadius.circular(20)), child: Text(done ? 'DONE' : '● LIVE', style: TextStyle(color: done ? C.greenMid : C.red, fontWeight: FontWeight.w800, fontSize: 11))),
              ]),
              const SizedBox(height: 16),
              for (var i = 0; i < 5; i++)
                Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
                  AnimatedContainer(duration: const Duration(milliseconds: 400), width: 26, height: 26, decoration: BoxDecoration(shape: BoxShape.circle, color: i <= o.stage ? C.green : context.card, border: Border.all(color: i <= o.stage ? C.green : context.line, width: 2)), child: Center(child: i <= o.stage ? const Icon(Icons.check, color: Colors.white, size: 14) : Text('${i + 1}', style: TextStyle(fontSize: 11, color: context.muted)))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(stageNames[i], style: TextStyle(fontWeight: FontWeight.w800, color: i <= o.stage ? null : context.muted)), Text(i <= o.stage ? fmtTime(o.placedAt.add(Duration(minutes: i * 8))) : stageText[i], style: TextStyle(color: context.muted, fontSize: 11))])),
                ])),
              const SizedBox(height: 10),
              AppCard(child: Row(children: [
                const CircleAvatar(radius: 24, backgroundColor: C.green, child: Text('RK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('YOUR DELIVERY PARTNER', style: TextStyle(color: context.muted, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .8)), const Text('Rahul Kumar', style: TextStyle(fontWeight: FontWeight.w800)), Text('★ 4.9 · 1,240 deliveries', style: TextStyle(color: context.muted, fontSize: 11))])),
                RoundIcon(Icons.phone_outlined, bg: C.tint, fg: C.greenDark, onTap: () => toast('Calling Rahul Kumar…')),
                const SizedBox(width: 8),
                RoundIcon(Icons.chat_bubble_outline, bg: C.tint, fg: C.greenDark, onTap: () => push(context, const ChatScreen())),
              ])),
              AppCard(onTap: () { s.viewOrderId = o.id; push(context, const OrderDetailScreen()); }, child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('View order summary', style: TextStyle(fontWeight: FontWeight.w800)), Icon(Icons.chevron_right)])),
              if (done) GreenButton('Rate your order', onTap: () => push(context, const RatingScreen())) else GreenButton('Simulate delivered order', secondary: true, onTap: () { s.markDelivered(o); push(context, const RatingScreen()); }),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final double progress;
  _RoutePainter(this.progress);
  @override
  void paint(Canvas c, Size s) {
    final g = Paint()..color = C.tint2..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 36) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), g);
    }
    for (double y = 0; y < s.height; y += 36) {
      c.drawLine(Offset(0, y), Offset(s.width, y), g);
    }
    final a = Offset(s.width * .18, s.height * .72), b = Offset(s.width * .82, s.height * .3);
    final mid = Offset(s.width * .3, s.height * .25);
    final path = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
    c.drawPath(path, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round);
    final m = path.computeMetrics().first;
    c.drawPath(m.extractPath(0, m.length * progress.clamp(0.0, 1.0).toDouble()), Paint()..color = C.green..style = PaintingStyle.stroke..strokeWidth = 6..strokeCap = StrokeCap.round);
    void pin(Offset p, IconData ic, Color col) {
      c.drawCircle(p, 20, Paint()..color = col);
      final tp = TextPainter(text: TextSpan(text: String.fromCharCode(ic.codePoint), style: TextStyle(fontSize: 22, fontFamily: ic.fontFamily, color: Colors.white)), textDirection: TextDirection.ltr)..layout();
      tp.paint(c, p - Offset(tp.width / 2, tp.height / 2));
    }
    pin(a, Icons.restaurant, C.greenMid);
    pin(b, Icons.home, C.greenDark);
    final rp = m.getTangentForOffset(m.length * progress.clamp(0.0, 1.0).toDouble())!.position;
    c.drawCircle(rp, 22, Paint()..color = C.green.withOpacity(.25));
    c.drawCircle(rp, 15, Paint()..color = C.yellow);
    final tp = TextPainter(text: const TextSpan(text: 'R', style: TextStyle(color: C.ink, fontWeight: FontWeight.w900, fontSize: 14)), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, rp - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_RoutePainter o) => o.progress != progress;
}

// --------------------------------------------------------------- RATING
class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});
  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int food = 0, rider = 0;
  final tags = <String>{}, rtags = <String>{};
  final text = TextEditingController();
  String? err;
  Widget block(String title, int v, ValueChanged<int> set, List<String> opts, Set<String> picked) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 6),
        Row(children: [for (var i = 1; i <= 5; i++) IconButton(onPressed: () => set(i), icon: Icon(v >= i ? Icons.star_rounded : Icons.star_border_rounded, size: 38, color: v >= i ? const Color(0xFFFFB300) : C.muted))]),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final o in opts) PillChip(o, selected: picked.contains(o), onTap: () => setState(() => picked.contains(o) ? picked.remove(o) : picked.add(o)))]),
        const SizedBox(height: 16),
      ]);
  @override
  Widget build(BuildContext context) {
    final s = read(context);
    final o = s.curOrder;
    return InnerPage(title: 'Rate your order', eyebrow: 'YOUR FEEDBACK', children: [
      Center(child: Container(width: 72, height: 72, decoration: const BoxDecoration(color: C.tint, shape: BoxShape.circle), child: const Icon(Icons.check, color: C.greenDark, size: 36))),
      const SizedBox(height: 10),
      const Center(child: Text('Order delivered!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
      Center(child: Padding(padding: const EdgeInsets.only(top: 4, bottom: 18), child: Text('We hope you enjoyed your meal from ${o == null ? 'Foodzy' : s.rest(o.rid).name}.', textAlign: TextAlign.center, style: TextStyle(color: context.muted)))),
      block('How was the food?', food, (v) => setState(() { food = v; err = null; }), ['Delicious', 'Good portions', 'Fresh', 'Well packed'], tags),
      block("How was Rahul's delivery?", rider, (v) => setState(() => rider = v), ['Polite', 'On time', 'Handled with care'], rtags),
      TextField(controller: text, maxLines: 3, decoration: InputDecoration(hintText: 'Share more about your experience (optional)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
      ErrText(err),
      const SizedBox(height: 14),
      GreenButton('Submit feedback', onTap: () {
        if (food == 0) return setState(() => err = 'Please rate the food to continue');
        if (o != null) s.rateOrder(o, Rated(food, rider, [...tags, ...rtags], text.text));
        popToRoot(context);
      }),
    ]);
  }
}
