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
import 'auth.dart';
import 'checkout.dart';

// --------------------------------------------------------- EDIT PROFILE
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name = TextEditingController(text: read(context).user.name);
  late final email = TextEditingController(text: read(context).user.email);
  late final phone = TextEditingController(text: fmtPhone(read(context).user.phone));
  final errs = <String, String>{};
  void _save() {
    errs.clear();
    if (name.text.trim().length < 2) errs['name'] = 'Enter your full name';
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text)) errs['email'] = 'Enter a valid email address';
    final d = phone.text.replaceAll(RegExp(r'\D'), '');
    if (d.length != 10) errs['phone'] = 'Enter a valid 10-digit mobile number';
    setState(() {});
    if (errs.isNotEmpty) return;
    read(context).updateUser(name.text.trim(), email.text.trim(), d);
    toast('Profile updated');
    pop(context);
  }

  @override
  Widget build(BuildContext context) => InnerPage(title: 'Edit profile', eyebrow: 'MY ACCOUNT', children: [
        Center(child: Stack(children: [CircleAvatar(radius: 42, backgroundColor: C.green, child: Text(initials(name.text), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800))), Positioned(right: 0, bottom: 0, child: GestureDetector(onTap: () => toast('Photo upload is not available in the demo'), child: Container(width: 30, height: 30, decoration: BoxDecoration(color: context.card, shape: BoxShape.circle, border: Border.all(color: C.green)), child: const Icon(Icons.edit, size: 15, color: C.greenDark))))])),
        const SizedBox(height: 20),
        AppField(label: 'Full name', controller: name, error: errs['name'], onChanged: (_) => setState(() {})),
        AppField(label: 'Email address', controller: email, error: errs['email'], keyboard: TextInputType.emailAddress),
        AppField(label: 'Mobile number', controller: phone, error: errs['phone'], keyboard: TextInputType.number, maxLength: 11, onChanged: (v) {
          final f = fmtPhone(v.replaceAll(RegExp(r'\D'), ''));
          if (f != v) phone.value = TextEditingValue(text: f, selection: TextSelection.collapsed(offset: f.length));
        }),
        const SizedBox(height: 8),
        GreenButton('Save changes', onTap: _save),
      ]);
}

// -------------------------------------------------------------- ORDERS
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool bookings = false;
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    return InnerPage(title: 'Your orders', eyebrow: 'ORDER HISTORY', children: [
      Row(children: [
        Expanded(child: PillChip('Orders (${s.orders.length})', selected: !bookings, onTap: () => setState(() => bookings = false))),
        const SizedBox(width: 8),
        Expanded(child: PillChip('Table bookings (${s.bookings.length})', selected: bookings, onTap: () => setState(() => bookings = true))),
      ]),
      const SizedBox(height: 14),
      if (!bookings) ...[
        if (s.orders.isEmpty) EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', text: 'Your delicious order history will appear here.', action: 'Order now', onAction: () => popToRoot(context)),
        for (final o in s.orders)
          AppCard(child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FoodImage(pos: s.rest(o.rid).pos, width: 56, height: 56, radius: 14),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.rest(o.rid).name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), Text(o.lines.map((l) => '${l.qty}× ${l.name}').join(', '), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.muted, fontSize: 12)), Text('${fmtDate(o.placedAt)}, ${fmtTime(o.placedAt)}', style: TextStyle(color: context.muted, fontSize: 11))])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: o.stage < 4 ? const Color(0xFFFFF3D1) : C.tint, borderRadius: BorderRadius.circular(10)), child: Text(stageLabel[o.stage], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: o.stage < 4 ? const Color(0xFFA06B00) : C.greenMid))),
            ]),
            const Divider(height: 22),
            Row(children: [
              Text('₹${o.bill.total}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const Spacer(),
              TextButton(onPressed: () { s.viewOrderId = o.id; push(context, const OrderDetailScreen()); }, child: const Text('View details', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800))),
              SizedBox(width: 92, child: GreenButton(o.stage < 4 ? 'Track' : 'Reorder', small: true, onTap: () {
                if (o.stage < 4) { s.curOrderId = o.id; push(context, const TrackingScreen()); } else { s.reorder(o); push(context, const CartScreen()); }
              })),
            ]),
          ])),
      ] else ...[
        if (s.bookings.isEmpty) EmptyState(icon: Icons.restaurant, title: 'No table bookings', text: 'Reserve a table at the best restaurants near you.', action: 'Book a table', onAction: () => popToRoot(context)),
        for (final b in s.bookings)
          AppCard(child: Column(children: [
            Row(children: [FoodImage(pos: pct(20, 30), width: 56, height: 56, radius: 14), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(b.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), Text('${b.guests} guest${b.guests > 1 ? 's' : ''} · ${b.who}', style: TextStyle(color: context.muted, fontSize: 12)), Text('${b.date} · ${b.time}', style: TextStyle(color: context.muted, fontSize: 11))])), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFFFF3D1), borderRadius: BorderRadius.circular(10)), child: const Text('Booked', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFA06B00))))]),
            const Divider(height: 22),
            Row(children: [Text(b.id, style: const TextStyle(fontWeight: FontWeight.w800)), const Spacer(), TextButton(onPressed: () => s.cancelBooking(b.id), child: const Text('Cancel booking', style: TextStyle(color: C.red, fontWeight: FontWeight.w800)))]),
          ])),
      ],
    ]);
  }
}

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final o = s.orders.where((x) => x.id == s.viewOrderId).isNotEmpty ? s.orders.firstWhere((x) => x.id == s.viewOrderId) : (s.orders.isNotEmpty ? s.orders.first : null);
    if (o == null) return InnerPage(title: 'Order details', eyebrow: 'ORDER SUMMARY', children: [EmptyState(icon: Icons.receipt_long_outlined, title: 'Order not found', text: 'Open an order from your history.', action: 'Your orders', onAction: () => pop(context))]);
    final r = s.rest(o.rid);
    void invoice() {
      final txt = ['FOODZY INVOICE', 'Order ${o.id}', '${r.name} · ${fmtDate(o.placedAt)} ${fmtTime(o.placedAt)}', '', ...o.lines.map((l) => '${l.qty} x ${l.name} (${l.opts.isEmpty ? 'Regular' : l.opts})  Rs.${l.price * l.qty}'), '', 'Item total  Rs.${o.bill.items}', 'Delivery    Rs.${o.bill.delivery}', 'GST         Rs.${o.bill.gst}', 'Platform    Rs.${o.bill.platform}', 'Discount   -Rs.${o.bill.discount}', 'Tip         Rs.${o.bill.tip}', 'TOTAL       Rs.${o.bill.total}', 'Paid via ${o.method}', 'Delivered to ${o.addr}'].join('\n');
      Clipboard.setData(ClipboardData(text: txt));
      toast('Invoice copied to clipboard'); // TODO(backend): download a real PDF invoice
    }
    return InnerPage(
      title: 'Order details', eyebrow: 'ORDER SUMMARY',
      action: RoundIcon(Icons.help_outline, onTap: () => push(context, const HelpScreen())),
      children: [
        AppCard(color: o.stage < 4 ? const Color(0xFFFFF8E1) : context.tintBg, child: Row(children: [Icon(o.stage < 4 ? Icons.access_time : Icons.check_circle, color: o.stage < 4 ? const Color(0xFFC98A00) : C.greenDark, size: 30), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(stageLabel[o.stage], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), Text('${fmtDate(o.placedAt)}, ${fmtTime(o.placedAt)}', style: TextStyle(color: context.muted, fontSize: 12))])])),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text('Order #${o.id}', style: TextStyle(color: context.muted, fontSize: 12)),
          const SizedBox(height: 8),
          for (final l in o.lines) Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [VegDot(l.nonVeg), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${l.qty} × ${l.name}', style: const TextStyle(fontWeight: FontWeight.w600)), Text(l.opts.isEmpty ? 'Regular' : l.opts, style: TextStyle(color: context.muted, fontSize: 11))])), Text('₹${l.price * l.qty}', style: const TextStyle(fontWeight: FontWeight.w700))])),
        ])),
        BillCard(o.bill),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Delivery address', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(o.addr, style: TextStyle(color: context.muted, fontSize: 13)), const SizedBox(height: 8), Text('Paid via ${o.method}', style: const TextStyle(color: C.greenDark, fontWeight: FontWeight.w700, fontSize: 12))])),
        GreenButton('Copy invoice', secondary: true, icon: Icons.download_outlined, onTap: invoice),
        const SizedBox(height: 10),
        if (o.stage < 4) GreenButton('Track order', onTap: () { s.curOrderId = o.id; push(context, const TrackingScreen()); }) else ...[
          GreenButton(o.rated != null ? 'You rated ${o.rated!.food}★ · Rate again' : 'Rate this order', onTap: () { s.curOrderId = o.id; push(context, const RatingScreen()); }),
          const SizedBox(height: 10),
          GreenButton('Reorder', secondary: true, onTap: () { s.reorder(o); push(context, const CartScreen()); }),
        ],
      ],
    );
  }
}

// ------------------------------------------------------------ ADDRESSES
class AddressesScreen extends StatelessWidget {
  final bool selectMode;
  const AddressesScreen({super.key, this.selectMode = false});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    return InnerPage(title: 'Saved addresses', eyebrow: 'DELIVERY', children: [
      GreenButton('Add new address', secondary: true, icon: Icons.add, onTap: () => push(context, const AddAddressScreen())),
      const SizedBox(height: 14),
      if (s.addrs.isEmpty) const EmptyState(icon: Icons.location_on_outlined, title: 'No saved addresses', text: 'Add an address to get food delivered.'),
      for (final a in s.addrs)
        AppCard(
          color: s.selAddr == a.id ? context.tintBg : null,
          border: s.selAddr == a.id ? Border.all(color: C.green, width: 1.6) : null,
          onTap: () { s.selectAddress(a.id); if (selectMode) pop(context); },
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(12)), child: Icon(a.label == 'Home' ? Icons.home_outlined : Icons.location_on_outlined, color: C.greenDark)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Text(a.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), if (s.selAddr == a.id) Container(margin: const EdgeInsets.only(left: 8), padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(10)), child: const Text('Delivering here', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)))]),
              Text(a.line, style: TextStyle(color: context.muted, fontSize: 12)),
              Text('${a.name} · ${a.phone}', style: TextStyle(color: context.muted, fontSize: 11)),
              Row(children: [
                TextButton(onPressed: () => push(context, AddAddressScreen(editId: a.id)), child: const Text('Edit', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800))),
                TextButton(onPressed: () => s.deleteAddress(a.id), child: const Text('Delete', style: TextStyle(color: C.red, fontWeight: FontWeight.w800))),
              ]),
            ])),
          ]),
        ),
    ]);
  }
}

class AddAddressScreen extends StatefulWidget {
  final String? editId;
  final void Function(BuildContext)? afterSave;
  const AddAddressScreen({super.key, this.editId, this.afterSave});
  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final flat = TextEditingController(), street = TextEditingController(), landmark = TextEditingController();
  String type = 'Home';
  final errs = <String, String>{};
  @override
  void initState() {
    super.initState();
    if (widget.editId != null) {
      final a = read(context).addrs.firstWhere((x) => x.id == widget.editId);
      final parts = a.line.split(', ');
      flat.text = parts.first;
      street.text = parts.skip(1).join(', ');
      type = a.label;
    }
  }

  void _save() {
    errs.clear();
    if (flat.text.trim().isEmpty) errs['flat'] = 'Enter flat, house or floor';
    if (street.text.trim().isEmpty) errs['street'] = 'Enter street or area';
    setState(() {});
    if (errs.isNotEmpty) return;
    final line = '${flat.text.trim()}, ${street.text.trim()}${landmark.text.trim().isNotEmpty ? ', near ${landmark.text.trim()}' : ''}';
    read(context).saveAddress(editId: widget.editId, label: type, line: line);
    if (widget.afterSave != null) {
      widget.afterSave!(context);
    } else {
      pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => InnerPage(
        title: widget.editId != null ? 'Edit address' : 'Add delivery address', eyebrow: 'DELIVERY',
        children: [
          Container(height: 120, decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(20)), child: Stack(alignment: Alignment.center, children: [const Icon(Icons.location_on, color: C.green, size: 44), Positioned(bottom: 10, child: GestureDetector(onTap: () { street.text = 'Indiranagar, Bengaluru 560038'; setState(() {}); toast('Location detected'); }, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.my_location, size: 14, color: C.greenDark), Text(' Use current location', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800, fontSize: 12))]))))])),
          const SizedBox(height: 18),
          AppField(label: 'Flat / House / Floor', controller: flat, hint: 'e.g. Flat 4B', error: errs['flat']),
          AppField(label: 'Street / Area', controller: street, hint: 'Enter street or locality', error: errs['street']),
          AppField(label: 'Landmark (optional)', controller: landmark, hint: 'Nearby landmark'),
          Wrap(spacing: 8, children: [for (final t in ['Home', 'Work', 'Other']) PillChip(t, selected: type == t, onTap: () => setState(() => type = t))]),
          const SizedBox(height: 20),
          GreenButton('Save address', onTap: _save),
        ],
      );
}

// ------------------------------------------------------------ FAVORITES
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool dishes = false;
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final rs = s.restaurants.where((r) => s.favR.contains(r.id)).toList();
    final ds = s.dishes.where((d) => s.favD.contains(d.id)).toList();
    return InnerPage(title: 'Favorites', eyebrow: 'YOUR PICKS', children: [
      Row(children: [Expanded(child: PillChip('Restaurants (${rs.length})', selected: !dishes, onTap: () => setState(() => dishes = false))), const SizedBox(width: 8), Expanded(child: PillChip('Dishes (${ds.length})', selected: dishes, onTap: () => setState(() => dishes = true)))]),
      const SizedBox(height: 14),
      if (!dishes) ...[
        if (rs.isEmpty) EmptyState(icon: Icons.favorite_border, title: 'No favorite restaurants', text: 'Tap the heart on restaurants you love.', action: 'Explore food', onAction: () => popToRoot(context)),
        for (final r in rs) RestaurantCard(r),
      ] else ...[
        if (ds.isEmpty) EmptyState(icon: Icons.favorite_border, title: 'No favorite dishes', text: 'Tap the heart on dishes you love.', action: 'Explore food', onAction: () => popToRoot(context)),
        for (final d in ds) DishCard(d, showRest: true),
      ],
    ]);
  }
}

// -------------------------------------------------------- NOTIFICATIONS
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    void open(String? to) {
      switch (to) {
        case 'coupons':
          push(context, const CouponsScreen());
          break;
        case 'tracking':
          push(context, const TrackingScreen());
          break;
        case 'orders':
          push(context, const OrdersScreen());
          break;
        case 'home':
          popToRoot(context);
          break;
      }
    }
    return InnerPage(
      title: 'Notifications', eyebrow: 'STAY UPDATED',
      action: TextButton(onPressed: s.markAllRead, child: const Text('Mark all read', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
      children: [
        if (s.notes.isEmpty) const EmptyState(icon: Icons.notifications_none, title: "You're all caught up", text: 'New offers and order updates will show up here.'),
        for (final n in s.notes)
          AppCard(
            color: n.read ? null : context.tintBg,
            onTap: () { s.markRead(n); open(n.to); },
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: context.card, shape: BoxShape.circle), child: Icon(n.icon, color: C.greenDark, size: 20)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(n.title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(n.text, style: TextStyle(color: context.muted, fontSize: 12, height: 1.3)), Text(n.time, style: TextStyle(color: context.muted, fontSize: 10))])),
              if (!n.read) Container(width: 9, height: 9, decoration: const BoxDecoration(color: C.green, shape: BoxShape.circle)),
            ]),
          ),
      ],
    );
  }
}

// ----------------------------------------------------------------- HELP
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});
  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  int open = 0;
  @override
  Widget build(BuildContext context) => InnerPage(title: 'Help & Support', eyebrow: "WE'RE HERE TO HELP", children: [
        const Text('Frequently asked questions', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 10),
        for (var i = 0; i < demoFaqs.length; i++)
          AppCard(onTap: () => setState(() => open = open == i ? -1 : i), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(demoFaqs[i][0], style: const TextStyle(fontWeight: FontWeight.w700))), AnimatedRotation(turns: open == i ? .25 : 0, duration: const Duration(milliseconds: 250), child: const Icon(Icons.chevron_right))]),
            AnimatedCrossFade(firstChild: const SizedBox(width: double.infinity), secondChild: Padding(padding: const EdgeInsets.only(top: 8), child: Text(demoFaqs[i][1], style: TextStyle(color: context.muted, height: 1.4, fontSize: 13))), crossFadeState: open == i ? CrossFadeState.showSecond : CrossFadeState.showFirst, duration: const Duration(milliseconds: 250)),
          ])),
        const SizedBox(height: 10),
        GreenButton('Chat with support', icon: Icons.chat_bubble_outline, onTap: () => push(context, const ChatScreen())),
      ]);
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final text = TextEditingController();
  final scroll = ScrollController();
  void _send(String t) {
    if (t.trim().isEmpty) return;
    read(context).sendChat(t);
    text.clear();
    Future.delayed(const Duration(milliseconds: 150), _down);
    Future.delayed(const Duration(milliseconds: 1300), _down);
  }

  void _down() {
    if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  Widget bubble(bool me, String t, String time) => Align(
        alignment: me ? Alignment.centerRight : Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 350), curve: Curves.easeOutBack,
          builder: (_, v, w) => Opacity(opacity: v.clamp(0.0, 1.0).toDouble(), child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: w)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.fromLTRB(14, 10, 14, 8), constraints: const BoxConstraints(maxWidth: 270),
            decoration: BoxDecoration(color: me ? C.green : context.tintBg, borderRadius: BorderRadius.only(topLeft: const Radius.circular(18), topRight: const Radius.circular(18), bottomLeft: Radius.circular(me ? 18 : 4), bottomRight: Radius.circular(me ? 4 : 18))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(t, style: TextStyle(color: me ? Colors.white : null, height: 1.35)), const SizedBox(height: 3), Text(time, style: TextStyle(fontSize: 9, color: me ? Colors.white70 : context.muted))]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    return InnerPage(
      title: 'Foodzy Support', eyebrow: 'LIVE CHAT',
      action: const Text('● Online', style: TextStyle(color: C.lime, fontWeight: FontWeight.w800, fontSize: 12)),
      bottom: Container(
        padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + MediaQuery.of(context).padding.bottom),
        color: context.card,
        child: Row(children: [
          Expanded(child: TextField(controller: text, onSubmitted: _send, decoration: InputDecoration(hintText: 'Type your message...', isDense: true, contentPadding: const EdgeInsets.all(14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(24))))),
          const SizedBox(width: 8),
          RoundIcon(Icons.send_rounded, bg: C.green, onTap: () => _send(text.text)),
        ]),
      ),
      children: [
        bubble(false, "Hi ${s.user.name.split(' ').first}! I'm Neha from Foodzy Support. How can I help you today?", 'Just now'),
        if (s.chat.isEmpty) Wrap(spacing: 8, runSpacing: 8, children: [for (final x in ['Where is my order?', 'Payment issue', 'Cancel my order']) PillChip(x, selected: false, onTap: () => _send(x))]),
        for (final m in s.chat) bubble(m.me, m.text, m.time),
      ],
    );
  }
}

// ------------------------------------------------------------- SETTINGS
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    Widget sw(String k, String label, bool v, {String? sub}) => SwitchListTile(contentPadding: EdgeInsets.zero, activeColor: C.green, value: v, onChanged: (_) => s.toggleSetting(k), title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: sub == null ? null : Text(sub));
    return InnerPage(title: 'Settings', eyebrow: 'PREFERENCES', children: [
      const Text('PREFERENCES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: C.muted)),
      sw('orders', 'Order updates', s.setOrders),
      sw('offers', 'Offers & promotions', s.setOffers),
      sw('email', 'Email notifications', s.setEmail),
      const SizedBox(height: 14),
      const Text('APP SETTINGS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: C.muted)),
      ListTile(contentPadding: EdgeInsets.zero, title: const Text('Language', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(s.lang), trailing: const Icon(Icons.chevron_right), onTap: s.cycleLanguage),
      sw('dark', 'Dark mode', s.dark, sub: s.dark ? 'On' : 'Off'),
      const SizedBox(height: 14),
      const Text('ACCOUNT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: C.muted)),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Delete account', style: TextStyle(fontWeight: FontWeight.w700, color: C.red)),
        trailing: const Icon(Icons.chevron_right, color: C.red),
        onTap: () async {
          final ok = await confirmDialog(context, icon: Icons.delete_outline, title: 'Delete your account?', text: "This clears your orders, favorites and saved data. This can't be undone.", ok: 'Delete');
          if (ok && context.mounted) { s.resetAll(); toast('Account deleted'); goLogin(context); }
        },
      ),
    ]);
  }
}

// -------------------------------------------------------------- BOOKING
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int guests = 2, day = 0;
  String time = '7:30 PM';
  static const wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const mn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final d = s.repo.dining().firstWhere((x) => x.id == s.bookId, orElse: () => s.repo.dining().first);
    final days = List.generate(4, (i) {
      final dt = DateTime.now().add(Duration(days: i));
      return [i == 0 ? 'Today' : i == 1 ? 'Tomorrow' : wd[dt.weekday - 1], '${dt.day}', '${dt.day} ${mn[dt.month - 1]}'];
    });
    return Scaffold(
      body: Column(children: [
        Stack(children: [FoodImage(pos: d.pos, width: double.infinity, height: 190), Positioned(top: MediaQuery.of(context).padding.top + 8, left: 14, child: RoundIcon(Icons.arrow_back_ios_new_rounded, bg: Colors.black38, onTap: () => pop(context)))]),
        Expanded(
          child: Transform.translate(
            offset: const Offset(0, -22),
            child: Container(
              decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
              child: ListView(padding: const EdgeInsets.all(20), children: [
                const Text('TABLE RESERVATION', style: TextStyle(color: C.greenDark, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                Text(d.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -1)),
                Text('${d.area} · ${d.cuisine}', style: TextStyle(color: context.muted)),
                const SizedBox(height: 18),
                const Text('Select a date', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 10),
                Row(children: [for (var i = 0; i < 4; i++) Expanded(child: GestureDetector(onTap: () => setState(() => day = i), child: AnimatedContainer(duration: const Duration(milliseconds: 250), margin: EdgeInsets.only(right: i < 3 ? 8 : 0), padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: day == i ? C.green : context.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: day == i ? C.green : context.line)), child: Column(children: [Text(days[i][0], style: TextStyle(fontSize: 11, color: day == i ? Colors.white70 : context.muted)), Text(days[i][1], style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: day == i ? Colors.white : null))]))))]),
                const SizedBox(height: 18),
                const Text('Select a time', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final t in ['6:30 PM', '7:00 PM', '7:30 PM', '8:00 PM', '8:30 PM', '9:00 PM']) PillChip(t, selected: time == t, onTap: () => setState(() => time = t))]),
                const SizedBox(height: 18),
                Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Number of guests', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), Text('Maximum 10 guests per booking', style: TextStyle(color: C.muted, fontSize: 12))])), QtyCounter(qty: guests, onMinus: () => setState(() => guests = max(1, guests - 1)), onPlus: () => setState(() => guests = min(10, guests + 1)))]),
                const SizedBox(height: 18),
                Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(16)), child: Row(children: [const Icon(Icons.local_offer_outlined, color: C.greenDark), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d.off, style: const TextStyle(fontWeight: FontWeight.w800)), Text('Applied automatically at the restaurant', style: TextStyle(color: context.muted, fontSize: 11))]))])),
                const SizedBox(height: 18),
                GreenButton('Confirm booking', onTap: () {
                  s.addBooking(Booking('FDB${20000 + Random().nextInt(79999)}', d.name, '${days[day][0]}, ${days[day][2]}', time, guests, s.user.name));
                  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const BookingSuccessScreen()));
                }),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final b = s.bookings.isNotEmpty ? s.bookings.first : null;
    return Scaffold(
      body: Stack(children: [
        Padding(padding: const EdgeInsets.all(26), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 800), curve: Curves.elasticOut, builder: (_, v, w) => Transform.scale(scale: v, child: w), child: Container(width: 100, height: 100, decoration: BoxDecoration(gradient: buttonGradient, shape: BoxShape.circle, boxShadow: [BoxShadow(color: C.green.withOpacity(.3), spreadRadius: 14)]), child: const Icon(Icons.check, color: Colors.white, size: 52))),
          const SizedBox(height: 30),
          const Text('TABLE BOOKED', style: TextStyle(color: C.greenDark, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
          const SizedBox(height: 8),
          const Text('Your table is\nreserved!', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.1, letterSpacing: -1)),
          const SizedBox(height: 8),
          Text('We look forward to hosting you at ${b?.name ?? ''}.', textAlign: TextAlign.center, style: TextStyle(color: context.muted)),
          const SizedBox(height: 22),
          Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(18)), child: Column(children: [Text(b?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), Text('${b?.date} · ${b?.time}'), Text('${b?.guests} guest${(b?.guests ?? 1) > 1 ? 's' : ''} · ${b?.who}', style: TextStyle(color: context.muted)), const SizedBox(height: 6), Text('Booking ID · ${b?.id}', style: TextStyle(color: context.muted, fontSize: 12))])),
          const SizedBox(height: 22),
          GreenButton('Done', onTap: () => popToRoot(context)),
          TextButton(onPressed: () { popToRoot(context); push(context, const OrdersScreen()); }, child: const Text('View my bookings', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w800))),
        ])),
        const Positioned.fill(child: Confetti()),
      ]),
    );
  }
}

// --------------------------------------------------------------- STATES
class StatesScreen extends StatefulWidget {
  const StatesScreen({super.key});
  @override
  State<StatesScreen> createState() => _StatesScreenState();
}

class _StatesScreenState extends State<StatesScreen> {
  String state = 'Loading';
  @override
  Widget build(BuildContext context) => InnerPage(title: 'Prototype states', eyebrow: 'DEVELOPER', children: [
        Wrap(spacing: 8, runSpacing: 8, children: [for (final x in ['Loading', 'No orders', 'No favorites', 'Offline']) PillChip(x, selected: state == x, onTap: () => setState(() => state = x))]),
        const SizedBox(height: 14),
        if (state == 'Loading') const _Skeleton() else if (state == 'No orders') EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', text: 'Your delicious order history will appear here.', action: 'Order now', onAction: () => popToRoot(context)) else if (state == 'No favorites') EmptyState(icon: Icons.favorite_border, title: 'No favorites yet', text: 'Tap the heart on restaurants and dishes you love.', action: 'Explore food', onAction: () => popToRoot(context)) else EmptyState(icon: Icons.wifi_off, title: "You're offline", text: 'Check your internet connection and try again.', action: 'Try again', onAction: () => setState(() => state = 'Loading')),
      ]);
}

class _Skeleton extends StatefulWidget {
  const _Skeleton();
  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget box(double h, {double? w, double r = 14}) => AnimatedBuilder(animation: _c, builder: (_, __) => Container(height: h, width: w, decoration: BoxDecoration(borderRadius: BorderRadius.circular(r), gradient: LinearGradient(begin: Alignment(-1 + _c.value * 3, 0), end: Alignment(_c.value * 3, 0), colors: const [Color(0xFFEEF3F0), Color(0xFFDFEAE3), Color(0xFFEEF3F0)]))));
  @override
  Widget build(BuildContext context) => Column(children: [
        box(52, r: 18), const SizedBox(height: 14), box(130, r: 24), const SizedBox(height: 18),
        Row(children: [for (var i = 0; i < 4; i++) Padding(padding: const EdgeInsets.only(right: 12), child: box(64, w: 64, r: 32))]),
        const SizedBox(height: 18),
        for (var i = 0; i < 2; i++) Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(children: [box(84, w: 84), const SizedBox(width: 12), Expanded(child: Column(children: [box(12), const SizedBox(height: 8), box(12), const SizedBox(height: 8), box(12)]))])),
      ]);
}
