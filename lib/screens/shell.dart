import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../data/logic.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'account.dart';
import 'auth.dart';
import 'checkout.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    const labels = ['Delivery', 'Dining', 'Search', 'Profile'];
    const icons = [Icons.home_outlined, Icons.restaurant_outlined, Icons.search, Icons.person_outline];
    return Scaffold(
      body: Stack(children: [
        IndexedStack(index: tab, children: [
          HomeTab(onSearch: () => setState(() => tab = 2)),
          const DiningTab(),
          const SearchTab(),
          const ProfileTab(),
        ]),
        if (s.cartCount > 0 && (tab == 0 || tab == 2))
          Positioned(
            left: 14, right: 14, bottom: 90,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutBack,
              builder: (_, v, w) => Transform.translate(offset: Offset(0, (1 - v) * 80), child: w),
              child: CartBar(count: s.cartCount, amount: s.bill.items, onTap: () => push(context, const CartScreen())),
            ),
          ),
        Positioned(
          left: 0, right: 0, bottom: 0,
          child: Container(
            height: 78 + MediaQuery.of(context).padding.bottom,
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(color: context.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(28)), boxShadow: [BoxShadow(color: const Color(0xFF083C23).withOpacity(.16), blurRadius: 32, offset: const Offset(0, -12))]),
            child: Row(children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => tab = i),
                    child: Stack(alignment: Alignment.bottomCenter, clipBehavior: Clip.none, children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutBack,
                        top: tab == i ? -26 : 14,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 320),
                          width: tab == i ? 52 : 28, height: tab == i ? 52 : 28,
                          decoration: BoxDecoration(shape: BoxShape.circle, gradient: tab == i ? buttonGradient : null, border: tab == i ? Border.all(color: context.card, width: 4) : null, boxShadow: tab == i ? [BoxShadow(color: C.greenDark.withOpacity(.4), blurRadius: 18, offset: const Offset(0, 10))] : null),
                          child: Icon(icons[i], size: tab == i ? 24 : 24, color: tab == i ? Colors.white : context.muted),
                        ),
                      ),
                      Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(labels[i], style: TextStyle(fontSize: 10.5, fontWeight: tab == i ? FontWeight.w800 : FontWeight.w600, color: tab == i ? C.greenMid : context.muted))),
                    ]),
                  ),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class CartBar extends StatelessWidget {
  final int count, amount;
  final VoidCallback onTap;
  const CartBar({super.key, required this.count, required this.amount, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(gradient: buttonGradient, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: C.greenDark.withOpacity(.4), blurRadius: 28, offset: const Offset(0, 14))]),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$count item${count > 1 ? 's' : ''} added', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)), Text('₹$amount', style: const TextStyle(color: Colors.white70, fontSize: 11))]),
            const Row(children: [Text('View Cart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)), SizedBox(width: 6), Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 18)]),
          ]),
        ),
      );
}

// ------------------------------------------------------------------ HOME
class HomeTab extends StatelessWidget {
  final VoidCallback onSearch;
  const HomeTab({super.key, required this.onSearch});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final list = applyFilters(s.restaurants, s.filters);
    const cats = ['Biryani', 'Pizza', 'Burger', 'Thali', 'Chinese', 'Rolls', 'Cake', 'Ice Cream'];
    const quick = [['rating', 'Rating 4.0+'], ['veg', 'Pure Veg'], ['fast', 'Fast Delivery'], ['offers', 'Offers'], ['u300', 'Under ₹300']];
    return ListView(padding: const EdgeInsets.only(bottom: 170), children: [
      HeroHeader(
        leading: GestureDetector(
          onTap: () => push(context, const AddressesScreen(selectMode: true)),
          child: Row(children: [
            const Icon(Icons.location_on_outlined, color: Colors.white),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('DELIVERING TO', style: TextStyle(color: C.lime, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
              Row(children: [Text(s.addr.label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)), const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 18)]),
              SizedBox(width: 210, child: Text(s.addr.line, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 10))),
            ]),
          ]),
        ),
        trailing: GestureDetector(onTap: () => push(context, const ProfileTabPage()), child: CircleAvatar(radius: 21, backgroundColor: Colors.white, child: Text(initials(s.user.name), style: const TextStyle(color: C.greenMid, fontWeight: FontWeight.w800)))),
        eyebrow: 'FOODZY DELIVERY',
        title: 'Hungry? Great food,\nright at your door.',
        subtitle: 'Order from the best restaurants near you.',
        child: SearchPill(onTap: () { s.setSearch(''); onSearch(); }),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(16, 18, 16, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _OfferBanner(onTap: () => openRest(context, 'bh')),
        SectionTitle("What's on your mind?", action: 'See all', onAction: () { s.setSearch(''); onSearch(); }),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 350 + i * 60),
              curve: Curves.easeOutBack,
              builder: (_, v, w) => Transform.scale(scale: v.clamp(0.0, 1.0).toDouble(), child: w),
              child: GestureDetector(
                onTap: () { s.setSearch(cats[i]); onSearch(); },
                child: Column(children: [
                  Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: [BoxShadow(color: C.green.withOpacity(.25), blurRadius: 12, offset: const Offset(0, 6))]), child: ClipOval(child: FoodImage(pos: pct(((i * 17) % 100).toDouble(), ((i * 29) % 100).toDouble()), width: 66, height: 66))),
                  const SizedBox(height: 6),
                  Text(cats[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ),
      ])),
      const SizedBox(height: 10),
      SizedBox(
        height: 44,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          PillChip('Sort${s.filters.sort != 'Relevance' ? ': ${s.filters.sort}' : ''}', icon: Icons.tune, selected: s.filters.active, onTap: () => _filterSheet(context)),
          for (final q in quick) Padding(padding: const EdgeInsets.only(left: 8), child: PillChip(q[1], selected: s.filters.quick.contains(q[0]), onTap: () => s.toggleQuick(q[0]))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(children: [
          Text('${list.length} RESTAURANTS NEAR YOU', style: TextStyle(color: context.muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
          const SizedBox(height: 14),
          if (list.isEmpty) EmptyState(icon: Icons.tune, title: 'No restaurants match', text: 'Try removing a filter to see more places near you.', action: 'Clear filters', onAction: () => s.setFilters(Filters())) else for (final r in list) RestaurantCard(r),
        ]),
      ),
    ]);
  }
}

class ProfileTabPage extends StatelessWidget {
  const ProfileTabPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: ProfileTab(showBack: true));
}

class SearchPill extends StatelessWidget {
  final VoidCallback onTap;
  const SearchPill({super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(height: 52, padding: const EdgeInsets.symmetric(horizontal: 14), decoration: BoxDecoration(color: const Color(0xFFF3FAF6), borderRadius: BorderRadius.circular(18)), child: const Row(children: [Icon(Icons.search, color: C.muted), SizedBox(width: 10), Text('Search for restaurant, dish...', style: TextStyle(color: C.muted, fontSize: 13))])),
      );
}

class _OfferBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _OfferBanner({required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        height: 150,
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF06331F), Color(0xFF0F6B3C), C.green]), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: C.greenMid.withOpacity(.25), blurRadius: 28, offset: const Offset(0, 14))]),
        child: Row(children: [
          Expanded(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('WEEKEND FEAST', style: TextStyle(color: C.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
            const Text('Flat 50% OFF', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
            const Text('on your first three orders', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 10),
            GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Order now ', style: TextStyle(color: C.greenMid, fontWeight: FontWeight.w800, fontSize: 12)), Icon(Icons.arrow_forward, size: 14, color: C.greenMid)]))),
          ]))),
          ClipRRect(borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)), child: FoodImage(pos: pct(54, 30), width: 130, height: 150)),
        ]),
      );
}

Future<void> _filterSheet(BuildContext context) {
  final s = read(context);
  var f = s.filters.copy();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => StatefulBuilder(
      builder: (ctx, set) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(color: ctx.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: ctx.line, borderRadius: BorderRadius.circular(4)))),
          Row(children: [const Expanded(child: Text('Filter & sort', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))), IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close))]),
          const Text('SORT BY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
          for (final x in ['Relevance', 'Rating', 'Delivery time', 'Cost: low to high', 'Cost: high to low'])
            RadioListTile<String>(dense: true, contentPadding: EdgeInsets.zero, activeColor: C.green, value: x, groupValue: f.sort, onChanged: (v) => set(() => f.sort = v!), title: Text(x)),
          const SizedBox(height: 8),
          const Text('CUISINES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final c in ['North Indian', 'Biryani', 'Chinese', 'South Indian', 'Fast Food', 'Desserts']) PillChip(c, selected: f.cuisines.contains(c), onTap: () => set(() => f.cuisines.contains(c) ? f.cuisines.remove(c) : f.cuisines.add(c)))]),
          const SizedBox(height: 14),
          const Text('PRICE FOR TWO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
          Slider(value: f.maxCost, min: 200, max: 1200, divisions: 20, activeColor: C.green, onChanged: (v) => set(() => f.maxCost = v)),
          Center(child: Text(f.maxCost >= 1200 ? 'Any price' : 'Up to ₹${f.maxCost.round()}', style: const TextStyle(color: C.greenMid, fontWeight: FontWeight.w700))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: GreenButton('Clear all', secondary: true, onTap: () => set(() { final q = f.quick; f = Filters(quick: q); }))),
            const SizedBox(width: 10),
            Expanded(child: GreenButton('Apply filters', onTap: () { s.setFilters(f); Navigator.pop(ctx); })),
          ]),
        ])),
      ),
    ),
  );
}

// ---------------------------------------------------------------- SEARCH
class SearchTab extends StatefulWidget {
  const SearchTab({super.key});
  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  late final TextEditingController _c = TextEditingController(text: read(context).searchQ);
  late String _seen = read(context).searchQ;
  bool dishes = false;
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    if (s.searchQ != _seen) {
      _seen = s.searchQ;
      if (_c.text != s.searchQ) _c.text = s.searchQ;
    }
    final q = _c.text;
    final rs = q.isEmpty ? <Rest>[] : s.restaurants.where((r) => matches(q, [r.name, r.cuisine, ...r.tags])).toList();
    final ds = q.isEmpty ? <Dish>[] : s.dishes.where((d) => matches(q, [d.name, d.desc, d.cat, s.rest(d.rid).name])).toList();
    const trending = [['Chicken Biryani', 'biryani'], ['Masala Dosa', 'dosa'], ['Paneer Tikka', 'paneer'], ['Chocolate Cake', 'chocolate']];
    void setQ(String v) { _c.text = v; _seen = v; s.searchQ = v; setState(() {}); }
    return Column(children: [
      HeroHeader(
        eyebrow: 'SEARCH',
        title: 'Find your craving',
        child: Container(
          height: 52, padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: const Color(0xFFF3FAF6), borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const Icon(Icons.search, color: C.muted),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _c, style: const TextStyle(color: C.ink, fontSize: 14), onChanged: (v) { _seen = v; s.searchQ = v; setState(() {}); }, onSubmitted: s.remember, decoration: const InputDecoration(border: InputBorder.none, hintText: 'Search restaurants and dishes', hintStyle: TextStyle(color: C.muted, fontSize: 13)))),
            if (q.isNotEmpty) GestureDetector(onTap: () => setQ(''), child: const Icon(Icons.close, color: C.muted, size: 19)),
          ]),
        ),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 190), children: [
          if (q.isEmpty) ...[
            if (s.recents.isNotEmpty) ...[
              SectionTitle('Recent searches', action: 'Clear', onAction: s.clearRecents),
              for (final x in s.recents) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.history, color: C.muted), title: Text(x), trailing: const Icon(Icons.north_west, size: 16, color: C.muted), onTap: () => setQ(x)),
            ],
            const SectionTitle('Trending near you'),
            GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.6, children: [
              for (var i = 0; i < trending.length; i++)
                GestureDetector(onTap: () => setQ(trending[i][1]), child: ClipRRect(borderRadius: BorderRadius.circular(18), child: Stack(fit: StackFit.expand, children: [FoodImage(pos: pct(i * 30.0, i * 20.0)), Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]))), Positioned(left: 12, bottom: 10, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Trending #${i + 1}', style: const TextStyle(color: C.lime, fontSize: 10, fontWeight: FontWeight.w700)), Text(trending[i][0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))]))]))),
            ]),
            const SectionTitle('Popular cuisines'),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final x in ['North Indian', 'South Indian', 'Chinese', 'Italian', 'Desserts', 'Healthy']) PillChip(x, selected: false, onTap: () => setQ(x))]),
          ] else if (rs.isEmpty && ds.isEmpty)
            EmptyState(icon: Icons.search, title: 'No matches found', text: 'We couldn\'t find anything for “$q”. Try another dish or restaurant.')
          else ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PillChip('Restaurants (${rs.length})', selected: !dishes, onTap: () => setState(() => dishes = false))),
              const SizedBox(width: 8),
              Expanded(child: PillChip('Dishes (${ds.length})', selected: dishes, onTap: () => setState(() => dishes = true))),
            ]),
            Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text('${dishes ? ds.length : rs.length} results for “$q”', style: TextStyle(color: context.muted, fontSize: 12))),
            if (!dishes) ...[for (final r in rs) RestaurantCard(r)] else ...[for (final d in ds) DishCard(d, showRest: true)],
            if ((dishes ? ds : rs).isEmpty) Padding(padding: const EdgeInsets.all(18), child: Center(child: Text(dishes ? 'No dishes found. Check Restaurants.' : 'No restaurants found. Check Dishes.', style: TextStyle(color: context.muted)))),
          ],
        ]),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- DINING
class DiningTab extends StatefulWidget {
  const DiningTab({super.key});
  @override
  State<DiningTab> createState() => _DiningTabState();
}

class _DiningTabState extends State<DiningTab> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final list = s.repo.dining().where((x) => q.isEmpty || matches(q, [x.name, x.cuisine, x.area])).toList();
    return ListView(padding: const EdgeInsets.only(bottom: 120), children: [
      HeroHeader(
        eyebrow: 'FOODZY DINING', title: 'Great tables.\nBetter moments.', subtitle: 'Discover and book the best restaurants around you.',
        child: Container(height: 52, padding: const EdgeInsets.symmetric(horizontal: 14), decoration: BoxDecoration(color: const Color(0xFFF3FAF6), borderRadius: BorderRadius.circular(18)), child: Row(children: [const Icon(Icons.search, color: C.muted), const SizedBox(width: 10), Expanded(child: TextField(style: const TextStyle(color: C.ink, fontSize: 14), onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(border: InputBorder.none, hintText: 'Search restaurant or cuisine', hintStyle: TextStyle(color: C.muted, fontSize: 13))))])),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(16, 18, 16, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [C.greenMid, Color(0xFF25B96A)]), borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('BOOK & SAVE', style: TextStyle(color: C.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)), Text('Up to 30% OFF', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)), Text('on your total dining bill', style: TextStyle(color: Colors.white70, fontSize: 12))])),
        const SectionTitle('Popular for dining'),
        if (list.isEmpty) const EmptyState(icon: Icons.restaurant, title: 'No restaurants found', text: 'Try a different name or cuisine.') else for (final x in list) _DiningCard(x),
      ])),
    ]);
  }
}

class _DiningCard extends StatelessWidget {
  final DiningPlace d;
  const _DiningCard(this.d);
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () { read(context).bookId = d.id; push(context, const BookingScreen()); },
        child: Container(
          margin: const EdgeInsets.only(bottom: 14), height: 108,
          decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: const Color(0xFF0A3C23).withOpacity(.1), blurRadius: 24, offset: const Offset(0, 10))]),
          child: Row(children: [
            Stack(children: [ClipRRect(borderRadius: const BorderRadius.horizontal(left: Radius.circular(22)), child: FoodImage(pos: d.pos, width: 110, height: 108)), Positioned(left: 8, top: 8, child: RatingPill(d.rating))]),
            Expanded(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), const SizedBox(height: 3), Text('${d.cuisine} · ${d.dist}', style: TextStyle(color: context.muted, fontSize: 11)), const SizedBox(height: 6), Text(d.offer, style: const TextStyle(color: C.greenDark, fontWeight: FontWeight.w800, fontSize: 12))]))),
          ]),
        ),
      );
}

// --------------------------------------------------------------- PROFILE
class ProfileTab extends StatelessWidget {
  final bool showBack;
  const ProfileTab({super.key, this.showBack = false});
  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    final items = <List<Object>>[
      ['Your Orders', Icons.receipt_long_outlined, 0], ['Favorites', Icons.favorite_border, 1], ['Saved Addresses', Icons.location_on_outlined, 2], ['Payment Methods', Icons.credit_card, 3],
      ['Notifications', Icons.notifications_none, 4], ['Coupons & Offers', Icons.local_offer_outlined, 5], ['Help & Support', Icons.help_outline, 6], ['Settings', Icons.settings_outlined, 7],
    ];
    void open(int i) {
      final pages = <Widget>[const OrdersScreen(), const FavoritesScreen(), const AddressesScreen(), const PaymentScreen(manage: true), const NotificationsScreen(), const CouponsScreen(), const HelpScreen(), const SettingsScreen()];
      push(context, pages[i]);
    }
    final unread = s.notes.where((n) => !n.read).length;
    return ListView(padding: const EdgeInsets.only(bottom: 120), children: [
      HeroHeader(
        leading: showBack ? RoundIcon(Icons.arrow_back_ios_new_rounded, onTap: () => pop(context)) : null,
        eyebrow: 'MY ACCOUNT',
        child: Row(children: [
          CircleAvatar(radius: 32, backgroundColor: Colors.white, child: Text(initials(s.user.name), style: const TextStyle(color: C.greenMid, fontSize: 22, fontWeight: FontWeight.w800))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.user.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)), Text('+91 ${fmtPhone(s.user.phone)}', style: const TextStyle(color: Colors.white70, fontSize: 13))])),
          RoundIcon(Icons.edit_outlined, onTap: () => push(context, const EditProfileScreen())),
        ]),
      ),
      Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Container(padding: const EdgeInsets.symmetric(vertical: 14), decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: const Color(0xFF0A3C23).withOpacity(.1), blurRadius: 24, offset: const Offset(0, 10))]), child: Row(children: [
          _Stat('${s.orders.length}', 'Orders', () => open(0)), _Stat('${s.favR.length + s.favD.length}', 'Favorites', () => open(1)), _Stat('${s.repo.coupons().length}', 'Coupons', () => open(5)),
        ])),
        const SizedBox(height: 14),
        for (final it in items)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(12)), child: Icon(it[1] as IconData, color: C.greenDark, size: 20)),
            title: Text(it[0] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: it[2] == 4 && unread > 0 ? Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(10)), child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))) : const Icon(Icons.chevron_right),
            onTap: () => open(it[2] as int),
          ),
        ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 4), leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: context.tintBg, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.science_outlined, color: C.greenDark, size: 20)), title: const Text('Prototype states', style: TextStyle(fontWeight: FontWeight.w700)), trailing: const Icon(Icons.chevron_right), onTap: () => push(context, const StatesScreen())),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFFDECEA), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.logout, color: C.red, size: 20)),
          title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.w700, color: C.red)),
          onTap: () async {
            final ok = await confirmDialog(context, icon: Icons.logout, title: 'Log out of Foodzy?', text: "You'll need to verify your mobile number to sign in again.", ok: 'Log out');
            if (ok && context.mounted) { toast('Logged out'); goLogin(context); }
          },
        ),
        Padding(padding: const EdgeInsets.only(top: 10), child: Text('Foodzy v1.0 · Made with care in India', style: TextStyle(color: context.muted, fontSize: 11))),
      ])),
    ]);
  }
}

class _Stat extends StatelessWidget {
  final String v, l;
  final VoidCallback onTap;
  const _Stat(this.v, this.l, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: Column(children: [Text(v, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.greenMid)), Text(l, style: TextStyle(color: context.muted, fontSize: 12))])));
}
