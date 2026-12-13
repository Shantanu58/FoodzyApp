import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../data/logic.dart';
import '../data/models.dart';
import '../data/repository.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();
void toast(String msg) {
  final m = messengerKey.currentState;
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(msg, textAlign: TextAlign.center), duration: const Duration(milliseconds: 2000)));
}

class AppState extends ChangeNotifier {
  AppState(this.repo) {
    user = repo.currentUser();
    addrs = repo.savedAddresses();
    orders = repo.pastOrders();
    selAddr = addrs.first.id;
    notes = [
      AppNote(id: 'n1', icon: Icons.local_offer_outlined, title: 'Flat 50% OFF this weekend', text: 'Use FOODZY50 on your next order. T&C apply.', time: '1 hour ago', to: 'coupons'),
      AppNote(id: 'n2', icon: Icons.notifications_none, title: 'Lunch cravings?', text: 'Delicious thalis near you, starting at ₹149.', time: 'Yesterday', to: 'home'),
    ];
    _ticker = Timer.periodic(const Duration(seconds: 7), (_) => _advanceOrders());
  }

  final FoodRepository repo;
  Timer? _ticker;
  final _rnd = Random();

  late UserProfile user;
  late List<Address> addrs;
  late List<Order> orders;
  late List<AppNote> notes;
  late String selAddr;

  List<Line> cart = [];
  String? coupon;
  int tip = 0;
  String note = '';
  String selRid = 'bh';
  String searchQ = '';
  List<String> recents = ['Biryani', 'Butter chicken', 'Pizza'];
  List<String> favR = ['bh', 'pd'];
  List<String> favD = [];
  Filters filters = Filters();
  String defMethod = 'Google Pay';
  String? curOrderId, viewOrderId;
  bool setOrders = true, setOffers = true, setEmail = false, dark = false;
  String lang = 'English';
  List<ChatMsg> chat = [];
  List<Booking> bookings = [];
  String bookId = 'sr';

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void refresh() => notifyListeners();

  // ---- lookups ----
  List<Rest> get restaurants => repo.restaurants();
  List<Dish> get dishes => repo.dishes();
  Rest rest(String id) => restaurants.firstWhere((r) => r.id == id);
  Dish dish(String id) => dishes.firstWhere((d) => d.id == id);
  Address get addr => addrs.firstWhere((a) => a.id == selAddr, orElse: () => addrs.isNotEmpty ? addrs.first : Address(id: 'x', label: 'Add address', line: 'Tap to add a delivery address', name: '', phone: ''));
  int get cartCount => cart.fold(0, (s, l) => s + l.qty);
  Bill get bill => calcBill(cart, coupon, tip);
  Order? get curOrder {
    for (final o in orders) {
      if (o.id == curOrderId) return o;
    }
    for (final o in orders) {
      if (o.stage < 4) return o;
    }
    return null;
  }

  Bill calcBill(List<Line> lines, String? code, int tipAmt) {
    final items = lines.fold<int>(0, (s, l) => s + unitPrice(l, dish(l.dishId)) * l.qty);
    final rid = lines.isEmpty ? '' : dish(lines.first.dishId).rid;
    final cc = couponCheck(code, items);
    final free = rid.isNotEmpty && rest(rid).freeDel;
    final delivery = items == 0 || cc.free || free ? 0 : 35;
    final gst = (items * 0.05).round();
    final platform = items > 0 ? 4 : 0;
    final t = items > 0 ? tipAmt : 0;
    final total = max(0, items + delivery + gst + platform - cc.discount + t);
    return Bill(items: items, delivery: delivery, gst: gst, platform: platform, discount: cc.discount, tip: t, total: total, couponOk: cc.ok, couponMsg: cc.msg);
  }

  // ---- user ----
  void updateUser(String name, String email, String phone) {
    user = UserProfile(name, email, phone);
    notifyListeners();
  }

  // ---- favourites ----
  void toggleFavR(String id) {
    final had = favR.contains(id);
    had ? favR.remove(id) : favR.add(id);
    toast(had ? 'Removed from favorites' : 'Saved to favorites');
    notifyListeners();
  }

  void toggleFavD(String id) {
    final had = favD.contains(id);
    had ? favD.remove(id) : favD.add(id);
    toast(had ? 'Removed from favorites' : 'Saved to favorites');
    notifyListeners();
  }

  // ---- search ----
  void remember(String q) {
    final t = q.trim();
    if (t.isEmpty) return;
    recents = [t, ...recents.where((x) => x.toLowerCase() != t.toLowerCase())].take(5).toList();
    notifyListeners();
  }

  void setSearch(String q) {
    searchQ = q;
    notifyListeners();
  }

  void clearRecents() {
    recents = [];
    notifyListeners();
  }

  void setFilters(Filters f) {
    filters = f;
    notifyListeners();
  }

  void toggleQuick(String k) {
    final f = filters.copy();
    f.quick.contains(k) ? f.quick.remove(k) : f.quick.add(k);
    setFilters(f);
  }

  // ---- cart ----
  bool needsReplace(String dishId) => cart.isNotEmpty && dish(cart.first.dishId).rid != dish(dishId).rid;
  void clearCart() {
    cart = [];
    coupon = null;
    tip = 0;
    notifyListeners();
  }

  void addToCart(String dishId, {String? size, List<String> extras = const [], int qty = 1}) {
    final idx = cart.indexWhere((l) => l.dishId == dishId && l.size == size && l.extras.join() == extras.join());
    if (idx >= 0) {
      cart[idx] = cart[idx].copyWith(qty: cart[idx].qty + qty);
    } else {
      cart.add(Line(id: 'l${DateTime.now().microsecondsSinceEpoch}', dishId: dishId, qty: qty, size: size, extras: List.of(extras)));
    }
    toast('${dish(dishId).name} added to cart');
    notifyListeners();
  }

  void changeQty(String lineId, int delta) {
    final i = cart.indexWhere((l) => l.id == lineId);
    if (i < 0) return;
    final q = cart[i].qty + delta;
    if (q <= 0) {
      cart.removeAt(i);
    } else {
      cart[i] = cart[i].copyWith(qty: q);
    }
    if (cart.isEmpty) {
      coupon = null;
      tip = 0;
    }
    notifyListeners();
  }

  void updateLine(String lineId, String size, List<String> extras, int qty) {
    final i = cart.indexWhere((l) => l.id == lineId);
    if (i < 0) return;
    cart[i] = cart[i].copyWith(size: size, extras: extras, qty: qty);
    notifyListeners();
  }

  void setTip(int v) {
    tip = v;
    notifyListeners();
  }

  void setNote(String v) => note = v;

  /// Returns an error message, or null when applied.
  String? applyCoupon(String code) {
    if (cart.isEmpty) return 'Add items to your cart to use a coupon';
    if (!demoCoupons.any((c) => c.code == code)) return 'Invalid coupon code';
    final chk = couponCheck(code, bill.items);
    if (!chk.ok) return chk.msg;
    coupon = code;
    toast('$code applied');
    notifyListeners();
    return null;
  }

  void removeCoupon() {
    coupon = null;
    notifyListeners();
  }

  // ---- orders ----
  Order placeOrder(String method) {
    final a = addr;
    final b = bill;
    final o = Order(
      id: 'FZY${100000 + _rnd.nextInt(899999)}',
      rid: dish(cart.first.dishId).rid,
      lines: cart.map((l) {
        final d = dish(l.dishId);
        return OrderLine(d.name, [if (l.size != null) l.size!, ...l.extras].join(' · '), l.qty, unitPrice(l, d), d.nonVeg);
      }).toList(),
      bill: b,
      addr: '${a.label} · ${a.line}',
      method: method,
      placedAt: DateTime.now(),
    );
    orders.insert(0, o);
    curOrderId = o.id;
    viewOrderId = o.id;
    cart = [];
    coupon = null;
    tip = 0;
    note = '';
    addNote(Icons.receipt_long_outlined, 'Order confirmed', '${rest(o.rid).name} has accepted your order ${o.id}.', to: 'tracking');
    notifyListeners();
    return o;
  }

  void reorder(Order o) {
    final list = <Line>[];
    for (final l in o.lines) {
      final d = dishes.firstWhere((x) => x.name == l.name && x.rid == o.rid);
      final parts = l.opts.split(' · ').where((e) => e.isNotEmpty).toList();
      final size = parts.contains('Half') ? 'Half' : parts.contains('Full') ? 'Full' : null;
      list.add(Line(id: 'l${_rnd.nextInt(1 << 30)}', dishId: d.id, qty: l.qty, size: size, extras: parts.where((e) => demoExtras.containsKey(e)).toList()));
    }
    cart = list;
    selRid = o.rid;
    toast('Items added to your cart');
    notifyListeners();
  }

  void rateOrder(Order o, Rated r) {
    o.rated = r;
    addNote(Icons.star_border, 'Thanks for your feedback', 'You rated ${rest(o.rid).name} ${r.food}★.');
    toast('Thanks for your feedback!');
    notifyListeners();
  }

  void markDelivered(Order o) {
    o.stage = 4;
    _checkDelivered();
    notifyListeners();
  }

  void _advanceOrders() {
    var changed = false;
    for (final o in orders) {
      if (o.stage < 4) {
        o.stage++;
        changed = true;
      }
    }
    if (changed) {
      _checkDelivered();
      notifyListeners();
    }
  }

  void _checkDelivered() {
    for (final o in orders) {
      if (o.stage >= 4 && !o.notified) {
        o.notified = true;
        addNote(Icons.check_circle_outline, 'Order delivered', 'Your order ${o.id} from ${rest(o.rid).name} was delivered. Rate it!', to: 'orders');
        toast('Your order has been delivered');
      }
    }
  }

  // ---- addresses ----
  void selectAddress(String id) {
    selAddr = id;
    toast('Delivery address updated');
    notifyListeners();
  }

  void saveAddress({String? editId, required String label, required String line}) {
    if (editId != null) {
      final a = addrs.firstWhere((x) => x.id == editId);
      a.label = label;
      a.line = line;
      toast('Address updated');
    } else {
      final id = 'a${DateTime.now().millisecondsSinceEpoch}';
      addrs.add(Address(id: id, label: label, line: line, name: user.name, phone: user.phone));
      selAddr = id;
      toast('Address saved');
    }
    notifyListeners();
  }

  void deleteAddress(String id) {
    if (addrs.length == 1) {
      toast('Keep at least one address');
      return;
    }
    addrs.removeWhere((a) => a.id == id);
    if (selAddr == id) selAddr = addrs.first.id;
    toast('Address deleted');
    notifyListeners();
  }

  // ---- notifications ----
  void addNote(IconData icon, String title, String text, {String? to}) {
    notes.insert(0, AppNote(id: 'n${DateTime.now().microsecondsSinceEpoch}', icon: icon, title: title, text: text, time: 'Just now', to: to));
  }

  void markAllRead() {
    for (final n in notes) {
      n.read = true;
    }
    notifyListeners();
  }

  void markRead(AppNote n) {
    n.read = true;
    notifyListeners();
  }

  // ---- settings ----
  void setDefMethod(String m) {
    defMethod = m;
    notifyListeners();
  }

  void toggleSetting(String key) {
    switch (key) {
      case 'orders':
        setOrders = !setOrders;
        break;
      case 'offers':
        setOffers = !setOffers;
        break;
      case 'email':
        setEmail = !setEmail;
        break;
      case 'dark':
        dark = !dark;
        break;
    }
    notifyListeners();
  }

  void cycleLanguage() {
    const langs = ['English', 'हिन्दी', 'ಕನ್ನಡ'];
    lang = langs[(langs.indexOf(lang) + 1) % langs.length];
    toast('Language set to $lang');
    notifyListeners();
  }

  void resetAll() {
    cart = [];
    coupon = null;
    tip = 0;
    favR = [];
    favD = [];
    orders = [];
    chat = [];
    bookings = [];
    notes = [];
    user = repo.currentUser();
    notifyListeners();
  }

  // ---- chat ----
  void sendChat(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    chat.add(ChatMsg(true, t, fmtTime(DateTime.now())));
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1100), () {
      chat.add(ChatMsg(false, _reply(t), fmtTime(DateTime.now())));
      notifyListeners();
    });
  }

  String _reply(String t) {
    final l = t.toLowerCase();
    if (RegExp(r'order|track|where').hasMatch(l)) return 'Your order is being handled. You can track it live from Profile → Your Orders → Track.';
    if (RegExp(r'pay|refund|money').hasMatch(l)) return 'For payment issues, refunds are processed to your original payment method within 3–5 business days.';
    if (l.contains('cancel')) return 'I can help with that. Orders can be cancelled before the restaurant starts preparing them.';
    if (l.contains('thank')) return "You're welcome! Is there anything else I can help you with?";
    return 'Thanks for reaching out! A support executive will review this and get back to you shortly.';
  }

  // ---- dining ----
  void addBooking(Booking b) {
    bookings.insert(0, b);
    addNote(Icons.restaurant, 'Table booked', '${b.name} · ${b.date}, ${b.time} for ${b.guests}.', to: 'orders');
    notifyListeners();
  }

  void cancelBooking(String id) {
    bookings.removeWhere((b) => b.id == id);
    toast('Booking cancelled');
    notifyListeners();
  }
}
