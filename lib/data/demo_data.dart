import 'package:flutter/material.dart';
import 'models.dart';

/// All demo content lives here. When the backend is ready, replace
/// [DemoRepository] (repository.dart) with an API-backed implementation.
const demoRestaurants = <Rest>[
  Rest(id: 'bh', name: 'Biryani House', cuisine: 'Biryani, Mughlai, North Indian', tags: ['biryani', 'mughlai', 'north indian', 'chicken', 'kebab', 'rice'], rating: 4.6, time: 24, cost: 450, offer: '50% OFF up to ₹100', code: 'FOODZY50', pos: Alignment(0, -0.4), veg: false, area: 'Indiranagar', dist: '1.8 km'),
  Rest(id: 'pd', name: 'Punjabi Dhaba', cuisine: 'North Indian, Tandoor, Thali', tags: ['north indian', 'tandoor', 'thali', 'paneer', 'punjabi', 'butter chicken'], rating: 4.4, time: 31, cost: 350, offer: 'FREE DELIVERY', code: 'FREEDEL', pos: Alignment(-0.6, 0.3), veg: false, area: 'Koramangala', dist: '2.6 km', freeDel: true),
  Rest(id: 'pc', name: 'Pizza Corner', cuisine: 'Pizzas, Italian, Fast Food', tags: ['pizza', 'italian', 'fast food', 'burger', 'pasta'], rating: 4.3, time: 28, cost: 500, offer: '₹125 OFF above ₹499', code: '', pos: Alignment(0.8, 0), veg: false, area: 'HSR Layout', dist: '3.1 km'),
  Rest(id: 'dp', name: 'Dosa Plaza', cuisine: 'South Indian, Breakfast, Healthy', tags: ['south indian', 'dosa', 'idli', 'breakfast', 'healthy', 'veg'], rating: 4.5, time: 20, cost: 250, offer: '20% OFF above ₹199', code: '', pos: Alignment(0.4, 0.6), veg: true, area: 'Jayanagar', dist: '2.2 km'),
  Rest(id: 'dw', name: 'Dragon Wok', cuisine: 'Chinese, Asian, Rolls', tags: ['chinese', 'noodles', 'rolls', 'asian', 'momos'], rating: 4.2, time: 35, cost: 400, offer: '₹75 OFF above ₹399', code: 'TASTY75', pos: Alignment(-0.3, -0.1), veg: false, area: 'Indiranagar', dist: '2.0 km'),
  Rest(id: 'st', name: 'Sweet Tooth', cuisine: 'Desserts, Cakes, Ice Cream', tags: ['dessert', 'cake', 'ice cream', 'sweet', 'shake', 'veg'], rating: 4.7, time: 22, cost: 300, offer: 'Buy 1 Get 1 on shakes', code: '', pos: Alignment(-0.8, -0.6), veg: true, area: 'Church Street', dist: '3.4 km'),
];

int _seq = 0;
Dish _mk(String rid, String name, int price, String cat, bool nonVeg, String desc, {String rating = '4.4', bool rec = false, bool custom = false}) {
  final i = _seq++;
  return Dish(id: '$rid-$i', rid: rid, name: name, price: price, desc: desc, nonVeg: nonVeg, rating: rating, cat: cat, rec: rec, custom: custom, pos: pct(((i * 28) % 100).toDouble(), ((30 + i * 15) % 100).toDouble()));
}

final demoDishes = <Dish>[
  _mk('bh', 'Hyderabadi Chicken Biryani', 329, 'Biryani', true, 'Dum-cooked basmati rice, tender chicken and aromatic spices.', rating: '4.6', rec: true, custom: true),
  _mk('bh', 'Mutton Dum Biryani', 429, 'Biryani', true, 'Slow-cooked mutton layered with saffron rice.', rating: '4.7', rec: true, custom: true),
  _mk('bh', 'Veg Dum Biryani', 259, 'Biryani', false, 'Seasonal vegetables and fragrant rice sealed in dum.', rating: '4.3', custom: true),
  _mk('bh', 'Chicken 65', 229, 'Starters', true, 'Crispy fried chicken tossed with curry leaves and chillies.', rating: '4.5', rec: true),
  _mk('bh', 'Paneer 65', 219, 'Starters', false, 'Spicy fried paneer cubes with a tangy kick.', rating: '4.2'),
  _mk('bh', 'Butter Naan', 49, 'Breads', false, 'Soft tandoor-baked naan brushed with butter.'),
  _mk('bh', 'Double Ka Meetha', 119, 'Desserts', false, 'Hyderabadi bread pudding soaked in saffron milk.', rating: '4.6'),
  _mk('bh', 'Masala Chaas', 59, 'Beverages', false, 'Chilled spiced buttermilk.', rating: '4.3'),
  _mk('pd', 'Paneer Tikka Masala', 285, 'Main Course', false, 'Chargrilled cottage cheese in a rich, smoky tomato gravy.', rec: true, custom: true),
  _mk('pd', 'Butter Chicken', 349, 'Main Course', true, 'Classic creamy tomato curry with tandoori chicken.', rating: '4.7', rec: true, custom: true),
  _mk('pd', 'Dal Makhani & Jeera Rice', 249, 'Thali', false, 'Slow-cooked black lentils paired with fragrant rice.', rating: '4.5', rec: true),
  _mk('pd', 'Tandoori Chicken', 369, 'Starters', true, 'Charred, juicy chicken marinated overnight in spiced yoghurt.', rating: '4.5'),
  _mk('pd', 'Punjabi Veg Thali', 199, 'Thali', false, 'Dal, sabzi, roti, rice, salad and sweet.', rating: '4.3'),
  _mk('pd', 'Garlic Naan', 59, 'Breads', false, 'Tandoor naan topped with garlic and coriander.'),
  _mk('pd', 'Sweet Lassi', 79, 'Beverages', false, 'Thick, chilled yoghurt drink.', rating: '4.6'),
  _mk('pc', 'Margherita Pizza', 249, 'Pizza', false, 'Classic tomato, mozzarella and fresh basil.', rating: '4.3', rec: true, custom: true),
  _mk('pc', 'Pepperoni Pizza', 399, 'Pizza', true, 'Loaded with spicy pepperoni and melted cheese.', rating: '4.5', rec: true, custom: true),
  _mk('pc', 'Farmhouse Pizza', 349, 'Pizza', false, 'Onion, capsicum, mushroom and sweet corn.', rating: '4.2', custom: true),
  _mk('pc', 'Garlic Bread with Cheese', 129, 'Sides', false, 'Toasted baguette with garlic butter and cheese.', rec: true),
  _mk('pc', 'Pasta Alfredo', 279, 'Pasta', false, 'Penne in a creamy white sauce.', rating: '4.1'),
  _mk('pc', 'Cheese Burger', 199, 'Burgers', true, 'Juicy patty, cheddar, lettuce and house sauce.', rating: '4.2'),
  _mk('pc', 'Choco Lava Cake', 99, 'Desserts', false, 'Warm cake with a molten chocolate centre.', rating: '4.6'),
  _mk('dp', 'Masala Dosa', 129, 'Dosa', false, 'Crispy dosa with spiced potato filling and chutneys.', rating: '4.6', rec: true),
  _mk('dp', 'Idli Vada Combo', 99, 'Breakfast', false, 'Two idlis and a vada with sambar.', rating: '4.5', rec: true),
  _mk('dp', 'Ghee Podi Dosa', 159, 'Dosa', false, 'Dosa smeared with ghee and spicy gunpowder.', rating: '4.5', rec: true),
  _mk('dp', 'Mysore Masala Dosa', 149, 'Dosa', false, 'Red chutney spread with potato masala.'),
  _mk('dp', 'Rava Upma', 89, 'Breakfast', false, 'Roasted semolina cooked with veggies.', rating: '4.1'),
  _mk('dp', 'Medu Vada', 79, 'Breakfast', false, 'Crisp lentil doughnuts served hot.', rating: '4.3'),
  _mk('dp', 'Filter Coffee', 49, 'Beverages', false, 'Strong South Indian decoction coffee.', rating: '4.7'),
  _mk('dw', 'Veg Hakka Noodles', 189, 'Noodles', false, 'Wok-tossed noodles with crunchy vegetables.', rating: '4.2', rec: true),
  _mk('dw', 'Chicken Manchurian', 249, 'Starters', true, 'Fried chicken in a tangy soy-garlic sauce.', rating: '4.3', rec: true),
  _mk('dw', 'Schezwan Fried Rice', 219, 'Rice', false, 'Fiery fried rice with schezwan sauce.', rating: '4.1'),
  _mk('dw', 'Chicken Momos', 169, 'Starters', true, 'Steamed dumplings with spicy dip.', rec: true),
  _mk('dw', 'Paneer Roll', 149, 'Rolls', false, 'Spiced paneer wrapped in a flaky paratha.', rating: '4.0'),
  _mk('dw', 'Egg Roll', 129, 'Rolls', true, 'Egg-coated paratha with onions and sauces.', rating: '4.1'),
  _mk('dw', 'Chilli Chicken', 269, 'Starters', true, 'Indo-Chinese chilli chicken with peppers.', rating: '4.3'),
  _mk('st', 'Chocolate Truffle Cake', 449, 'Cakes', false, 'Rich dark chocolate ganache layered sponge.', rating: '4.8', rec: true),
  _mk('st', 'Red Velvet Pastry', 129, 'Cakes', false, 'Cream cheese frosting on velvety sponge.', rating: '4.6', rec: true),
  _mk('st', 'Belgian Chocolate Shake', 179, 'Shakes', false, 'Thick shake with Belgian chocolate.', rating: '4.7', rec: true),
  _mk('st', 'Brownie Sundae', 199, 'Ice Cream', false, 'Warm brownie, vanilla ice cream and fudge.', rating: '4.7', rec: true),
  _mk('st', 'Vanilla Ice Cream Tub', 249, 'Ice Cream', false, 'Creamy vanilla bean ice cream, 500 ml.'),
  _mk('st', 'Mango Cheesecake', 189, 'Cakes', false, 'Baked cheesecake with mango compote.', rating: '4.5'),
  _mk('st', 'Cold Coffee', 119, 'Shakes', false, 'Chilled coffee blended with ice cream.'),
];

const demoExtras = <String, int>{'Raita': 39, 'Salan': 29, 'Boiled egg': 25};

const demoCoupons = <Coupon>[
  Coupon('FOODZY50', '50% OFF up to ₹100', 'On orders above ₹299', 299, 'pct', 50, 100),
  Coupon('FREEDEL', 'Free delivery', 'Valid on any order', 0, 'free', 0, 0),
  Coupon('TASTY75', '₹75 OFF', 'On orders above ₹399', 399, 'flat', 75, 75),
];

const demoDining = <DiningPlace>[
  DiningPlace('sr', 'The Spice Route', '20% OFF on pre-booking', '4.7', Alignment(-0.6, -0.4), 'Indiranagar', 'North Indian · Fine Dining', '2.4 km', '20% OFF on your total bill'),
  DiningPlace('cc', 'Copper Chimney', 'Complimentary dessert', '4.5', Alignment(0.4, -0.4), 'Koramangala', 'Mughlai · Tandoor', '3.0 km', 'Complimentary dessert with mains'),
  DiningPlace('bs', 'Bangalore Social', '15% OFF on total bill', '4.4', Alignment(0, 0.6), 'HSR Layout', 'Continental · Bar & Kitchen', '3.6 km', '15% OFF on your total bill'),
  DiningPlace('ss', 'Saffron Sky', 'Free welcome drink', '4.6', Alignment(0.7, -0.6), 'MG Road', 'Rooftop · Multi-cuisine', '4.2 km', 'Free welcome drink per guest'),
];

const demoFaqs = <List<String>>[
  ['Where is my order?', "Open Profile → Your Orders and tap Track on the active order. You will see the rider's live progress and your estimated arrival time."],
  ['How do I cancel an order?', 'Orders can be cancelled before the restaurant starts preparing them. Chat with support from here and we will cancel it and refund the amount.'],
  ['I have a payment issue', 'If money was deducted but the order failed, it is refunded to your source account within 3–5 business days.'],
  ['How can I use a coupon?', 'Add items to your cart, tap Apply a coupon, and choose a code you are eligible for. The discount shows instantly in the bill.'],
  ['Food quality or packaging issue', 'Sorry about that! Open the order, tap Help and share a photo with us. We will refund or replace eligible items.'],
];