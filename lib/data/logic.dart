import 'demo_data.dart';
import 'models.dart';

String rupee(num n) => '₹${n.round()}';
String initials(String n) {
  final parts = n.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();
  return parts.isEmpty ? 'U' : parts;
}

String fmtPhone(String p) => p.length > 5 ? '${p.substring(0, 5)} ${p.substring(5)}' : p;
String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String fmtDate(DateTime d) {
  final n = DateTime.now();
  if (d.year == n.year && d.month == n.month && d.day == n.day) return 'Today';
  return '${d.day} ${_months[d.month - 1]}';
}

bool matches(String q, List<String> fields) {
  final hay = fields.join(' ').toLowerCase();
  return q.toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).every(hay.contains);
}

int unitPrice(Line l, Dish d) => (l.size == 'Full' ? d.fullPrice : d.price) + l.extras.fold(0, (s, e) => s + (demoExtras[e] ?? 0));

class CouponResult {
  final bool ok, free;
  final int discount;
  final String msg;
  const CouponResult(this.ok, this.discount, this.free, this.msg);
}

CouponResult couponCheck(String? code, int items) {
  if (code == null) return const CouponResult(false, 0, false, '');
  final matchesC = demoCoupons.where((c) => c.code == code);
  if (matchesC.isEmpty) return const CouponResult(false, 0, false, 'Invalid coupon code');
  final c = matchesC.first;
  if (items < c.min) return CouponResult(false, 0, false, 'Add ${rupee(c.min - items)} more to use ${c.code}');
  if (c.type == 'free') return const CouponResult(true, 0, true, '');
  final d = c.type == 'pct' ? ((items * c.val) / 100).round().clamp(0, c.max).toInt() : c.val;
  return CouponResult(true, d, false, '');
}

List<Rest> applyFilters(List<Rest> list, Filters f) {
  var out = list.where((r) {
    if (f.quick.contains('rating') && r.rating < 4) return false;
    if (f.quick.contains('veg') && !r.veg) return false;
    if (f.quick.contains('fast') && r.time > 25) return false;
    if (f.quick.contains('offers') && !r.offer.contains('OFF')) return false;
    if (f.quick.contains('u300') && r.cost > 300) return false;
    if (f.maxCost < 1200 && r.cost > f.maxCost) return false;
    if (f.cuisines.isNotEmpty && !f.cuisines.any((c) => matches(c, [r.cuisine, ...r.tags]))) return false;
    return true;
  }).toList();
  switch (f.sort) {
    case 'Rating':
      out.sort((a, b) => b.rating.compareTo(a.rating));
      break;
    case 'Delivery time':
      out.sort((a, b) => a.time.compareTo(b.time));
      break;
    case 'Cost: low to high':
      out.sort((a, b) => a.cost.compareTo(b.cost));
      break;
    case 'Cost: high to low':
      out.sort((a, b) => b.cost.compareTo(a.cost));
      break;
  }
  return out;
}

const stageEta = [28, 22, 15, 7, 0];
const stageNames = ['Order confirmed', 'Preparing your order', 'Picked up', 'On the way', 'Delivered'];
const stageText = ['Restaurant has received your order', 'The kitchen is cooking your meal', 'Your rider is at the restaurant', 'Arriving at your doorstep', 'Enjoy your meal!'];
const stageLabel = ['Confirmed', 'Preparing', 'Picked up', 'On the way', 'Delivered'];
