import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

AppState read(BuildContext c) => c.read<AppState>();
AppState watch(BuildContext c) => c.watch<AppState>();

Future<T?> push<T>(BuildContext c, Widget page) => Navigator.of(c).push<T>(PageRouteBuilder<T>(
      pageBuilder: (_, a, __) => page,
      transitionDuration: const Duration(milliseconds: 320),
      transitionsBuilder: (_, a, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: SlideTransition(position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: child),
      ),
    ));

void pop(BuildContext c) => Navigator.of(c).maybePop();
void popToRoot(BuildContext c) => Navigator.of(c).popUntil((r) => r.isFirst);

class FoodImage extends StatelessWidget {
  final Alignment pos;
  final double? width, height;
  final double radius;
  const FoodImage({super.key, this.pos = Alignment.center, this.width, this.height, this.radius = 0});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset('assets/food-spread.jpg', width: width, height: height, fit: BoxFit.cover, alignment: pos),
      );
}

/// Green hero header that drops in from the top.
class HeroHeader extends StatelessWidget {
  final String? eyebrow, title, subtitle;
  final Widget? leading, trailing, child;
  final double bottomRadius;
  const HeroHeader({super.key, this.eyebrow, this.title, this.subtitle, this.leading, this.trailing, this.child, this.bottomRadius = 30});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final items = <Widget>[
      if (leading != null || trailing != null)
        Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [leading ?? const SizedBox(), trailing ?? const SizedBox()])),
      if (eyebrow != null) Text(eyebrow!, style: const TextStyle(color: C.lime, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
      if (title != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(title!, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w500, height: 1.1, letterSpacing: -0.8))),
      if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(subtitle!, style: const TextStyle(color: Color(0xFFCFE9DA), fontSize: 13, height: 1.4))),
      if (child != null) Padding(padding: const EdgeInsets.only(top: 14), child: child),
    ];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutBack,
      builder: (_, v, w) => Transform.translate(offset: Offset(0, -(1 - v) * 160), child: Opacity(opacity: v.clamp(0.0, 1.0).toDouble(), child: w)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(18, top + 14, 18, 22),
        decoration: BoxDecoration(gradient: heroGradient, borderRadius: BorderRadius.vertical(bottom: Radius.circular(bottomRadius))),
        child: Stack(children: [
          Positioned(right: -70, top: -70, child: Container(width: 190, height: 190, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [const Color(0xFF8CFFBE).withOpacity(0.22), Colors.transparent])))),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < items.length; i++)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 500 + i * 80),
                curve: Curves.easeOutCubic,
                builder: (_, v, w) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -(1 - v) * 24), child: w)),
                child: items[i],
              ),
          ]),
        ]),
      ),
    );
  }
}

class RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color bg, fg;
  const RoundIcon(this.icon, {super.key, this.onTap, this.bg = const Color(0x29FFFFFF), this.fg = Colors.white});
  @override
  Widget build(BuildContext context) => InkResponse(onTap: onTap, child: Container(width: 42, height: 42, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Icon(icon, color: fg, size: 22)));
}

/// Inner page: green hero header + scrolling body + optional sticky bottom bar.
class InnerPage extends StatelessWidget {
  final String title, eyebrow;
  final Widget? action, bottom, header;
  final List<Widget> children;
  final EdgeInsets padding;
  final VoidCallback? onBack;
  final Color? bg;
  const InnerPage({super.key, required this.title, this.eyebrow = 'FOODZY', required this.children, this.action, this.bottom, this.header, this.padding = const EdgeInsets.fromLTRB(16, 18, 16, 24), this.onBack, this.bg});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: bg,
        body: Column(children: [
          HeroHeader(eyebrow: eyebrow, title: title, leading: RoundIcon(Icons.arrow_back_ios_new_rounded, onTap: onBack ?? () => pop(context)), trailing: action, bottomRadius: 26, child: header),
          Expanded(child: ListView(padding: padding, children: children)),
          if (bottom != null) bottom!,
        ]),
      );
}

class GreenButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool secondary, small;
  final IconData? icon;
  const GreenButton(this.label, {super.key, this.onTap, this.secondary = false, this.icon, this.small = false});
  @override
  Widget build(BuildContext context) {
    final fg = secondary ? C.greenDark : Colors.white;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          height: small ? 44 : 54,
          decoration: BoxDecoration(
            gradient: secondary ? null : buttonGradient,
            color: secondary ? context.card : null,
            borderRadius: BorderRadius.circular(small ? 14 : 16),
            border: secondary ? Border.all(color: C.tint2, width: 1.5) : null,
            boxShadow: secondary ? null : [BoxShadow(color: C.greenDark.withOpacity(0.28), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, color: fg, size: 19), const SizedBox(width: 8)],
              Text(label, style: TextStyle(color: fg, fontSize: small ? 13 : 15, fontWeight: FontWeight.w700)),
            ])),
          ),
        ),
      ),
    );
  }
}

class VegDot extends StatelessWidget {
  final bool nonVeg;
  const VegDot(this.nonVeg, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = nonVeg ? const Color(0xFFB3261E) : C.greenDark;
    return Container(width: 16, height: 16, padding: const EdgeInsets.all(3), decoration: BoxDecoration(border: Border.all(color: c, width: 1.4), borderRadius: BorderRadius.circular(3)), child: DecoratedBox(decoration: BoxDecoration(color: c, shape: BoxShape.circle)));
  }
}

class RatingPill extends StatelessWidget {
  final String value;
  const RatingPill(this.value, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: C.greenDark, borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)), const SizedBox(width: 3), const Icon(Icons.star_rounded, color: Colors.white, size: 12)]),
      );
}

class PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  const PillChip(this.label, {super.key, required this.selected, required this.onTap, this.icon});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? C.green : context.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? C.green : context.line),
            boxShadow: selected ? [BoxShadow(color: C.green.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4))] : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 14, color: selected ? Colors.white : null), const SizedBox(width: 5)],
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? Colors.white : null)),
          ]),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          if (action != null) GestureDetector(onTap: onAction, child: Text(action!, style: const TextStyle(color: C.greenDark, fontWeight: FontWeight.w700, fontSize: 12))),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, text, action;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.icon, required this.title, required this.text, this.action = '', this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
        child: Column(children: [
          Container(width: 84, height: 84, decoration: const BoxDecoration(color: C.tint, shape: BoxShape.circle), child: Icon(icon, size: 38, color: C.greenDark)),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: TextStyle(color: context.muted, height: 1.4)),
          if (action.isNotEmpty) ...[const SizedBox(height: 20), SizedBox(width: 220, child: GreenButton(action, onTap: onAction))],
        ]),
      );
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final Border? border;
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.onTap, this.color, this.border});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: color ?? context.card, borderRadius: BorderRadius.circular(20), border: border, boxShadow: [BoxShadow(color: const Color(0xFF0A3C23).withOpacity(0.07), blurRadius: 18, offset: const Offset(0, 6))]),
        child: Material(color: Colors.transparent, child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: padding, child: child))),
      );
}

class ErrText extends StatelessWidget {
  final String? text;
  const ErrText(this.text, {super.key});
  @override
  Widget build(BuildContext context) => text == null || text!.isEmpty ? const SizedBox() : Padding(padding: const EdgeInsets.only(top: 6, bottom: 4), child: Text(text!, style: const TextStyle(color: C.red, fontSize: 12, fontWeight: FontWeight.w500)));
}

class AppField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint, error;
  final TextInputType? keyboard;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  const AppField({super.key, required this.label, required this.controller, this.hint, this.error, this.keyboard, this.maxLength, this.onChanged});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: controller, keyboardType: keyboard, maxLength: maxLength, onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint, counterText: '', isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: error != null ? C.red : context.line, width: 1.2)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: error != null ? C.red : C.green, width: 1.6)),
            ),
          ),
          ErrText(error),
        ]),
      );
}

Future<bool> confirmDialog(BuildContext c, {required IconData icon, required String title, required String text, String cancel = 'Cancel', String ok = 'Confirm'}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(padding: const EdgeInsets.all(22), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 60, height: 60, decoration: const BoxDecoration(color: C.tint, shape: BoxShape.circle), child: Icon(icon, color: C.greenDark)),
        const SizedBox(height: 14),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: c.muted, height: 1.4)),
        const SizedBox(height: 20),
        Row(children: [Expanded(child: GreenButton(cancel, secondary: true, onTap: () => Navigator.pop(c, false))), const SizedBox(width: 10), Expanded(child: GreenButton(ok, onTap: () => Navigator.pop(c, true)))]),
      ])),
    ),
  );
  return r ?? false;
}

/// Adds a dish, asking to replace the cart when it belongs to another restaurant.
Future<void> addDish(BuildContext c, String dishId, {String? size, List<String> extras = const [], int qty = 1}) async {
  final s = read(c);
  if (s.needsReplace(dishId)) {
    final ok = await confirmDialog(c,
        icon: Icons.shopping_cart_outlined,
        title: 'Replace cart items?',
        text: 'Your cart has items from ${s.rest(s.dish(s.cart.first.dishId).rid).name}. Start a new cart with ${s.rest(s.dish(dishId).rid).name}?',
        cancel: 'Keep current', ok: 'Replace');
    if (!ok) return;
    s.clearCart();
  }
  s.addToCart(dishId, size: size, extras: extras, qty: qty);
}

class BillCard extends StatelessWidget {
  final Bill b;
  const BillCard(this.b, {super.key});
  Widget row(String l, String v, {Color? color}) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: TextStyle(color: color, fontSize: 13)), Text(v, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13))]));
  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Bill details', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 8),
          row('Item total', '₹${b.items}'),
          row('Delivery fee', b.delivery == 0 ? 'FREE' : '₹${b.delivery}'),
          row('GST & taxes', '₹${b.gst}'),
          row('Platform fee', '₹${b.platform}'),
          if (b.tip > 0) row('Delivery tip', '₹${b.tip}'),
          row('Coupon discount', '− ₹${b.discount}', color: C.greenDark),
          const Divider(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('To Pay', style: TextStyle(fontWeight: FontWeight.w800)), Text('₹${b.total}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))]),
        ]),
      );
}
