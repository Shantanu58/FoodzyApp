import 'demo_data.dart';
import 'models.dart';

/// The single seam between the UI/state and your data source.
///
/// TODO(backend): create `ApiRepository implements FoodRepository`, make the
/// methods return `Future`s, and swap it in inside `main.dart`.
abstract class FoodRepository {
  List<Rest> restaurants();
  List<Dish> dishes();
  List<Coupon> coupons();
  List<DiningPlace> dining();
  List<Address> savedAddresses();
  List<Order> pastOrders();
  UserProfile currentUser();
}

class DemoRepository implements FoodRepository {
  @override
  List<Rest> restaurants() => demoRestaurants;
  @override
  List<Dish> dishes() => demoDishes;
  @override
  List<Coupon> coupons() => demoCoupons;
  @override
  List<DiningPlace> dining() => demoDining;
  @override
  UserProfile currentUser() => UserProfile('Arjun Sharma', 'arjun.sharma@email.com', '9876543210');

  @override
  List<Address> savedAddresses() => [
        Address(id: 'a1', label: 'Home', line: '14, 12th Main Rd, Indiranagar, Bengaluru', name: 'Arjun Sharma', phone: '9876543210'),
        Address(id: 'a2', label: 'Work', line: 'Embassy Tech Village, Bellandur, Bengaluru', name: 'Arjun Sharma', phone: '9876543210'),
        Address(id: 'a3', label: 'Other', line: '42, Koramangala 5th Block, Bengaluru', name: 'Arjun Sharma', phone: '9876543210'),
      ];

  @override
  List<Order> pastOrders() {
    Order seed(String id, String rid, List<List<Object>> picks, int days) {
      final ds = demoDishes.where((d) => d.rid == rid).toList();
      final lines = picks.map((p) {
        final d = ds[p[0] as int];
        return OrderLine(d.name, '', p[1] as int, d.price, d.nonVeg);
      }).toList();
      final items = lines.fold<int>(0, (s, l) => s + l.price * l.qty);
      final gst = (items * 0.05).round();
      return Order(
        id: id, rid: rid, lines: lines, addr: 'Home · 14, 12th Main Rd, Indiranagar, Bengaluru', method: 'Google Pay',
        bill: Bill(items: items, delivery: 35, gst: gst, platform: 4, total: items + 35 + gst + 4),
        placedAt: DateTime.now().subtract(Duration(days: days)), stage: 4, notified: true,
      );
    }

    return [
      seed('FZY548201', 'pd', [[0, 1], [5, 2]], 4),
      seed('FZY431876', 'pc', [[0, 1], [3, 1]], 11),
    ];
  }
}
