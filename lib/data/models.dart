import 'package:flutter/material.dart';

Alignment pct(double x, double y) => Alignment(x / 50 - 1, y / 50 - 1);

class Rest {
  final String id, name, cuisine, offer, code, area, dist;
  final List<String> tags;
  final double rating;
  final int time, cost;
  final Alignment pos;
  final bool veg, freeDel;
  const Rest({required this.id, required this.name, required this.cuisine, required this.tags, required this.rating, required this.time, required this.cost, required this.offer, required this.code, required this.pos, required this.veg, required this.area, required this.dist, this.freeDel = false});
}

class Dish {
  final String id, rid, name, desc, rating, cat;
  final int price;
  final bool nonVeg, rec, custom;
  final Alignment pos;
  const Dish({required this.id, required this.rid, required this.name, required this.price, required this.desc, required this.nonVeg, required this.rating, required this.cat, required this.rec, required this.custom, required this.pos});
  int get fullPrice => ((price * 1.6) / 10).round() * 10;
}

class Coupon {
  final String code, title, desc, type;
  final int min, val, max;
  const Coupon(this.code, this.title, this.desc, this.min, this.type, this.val, this.max);
}

class DiningPlace {
  final String id, name, offer, rating, area, cuisine, dist, off;
  final Alignment pos;
  const DiningPlace(this.id, this.name, this.offer, this.rating, this.pos, this.area, this.cuisine, this.dist, this.off);
}

class Line {
  final String id, dishId;
  final int qty;
  final String? size;
  final List<String> extras;
  const Line({required this.id, required this.dishId, required this.qty, this.size, this.extras = const []});
  Line copyWith({int? qty, String? size, List<String>? extras}) => Line(id: id, dishId: dishId, qty: qty ?? this.qty, size: size ?? this.size, extras: extras ?? this.extras);
}

class Bill {
  final int items, delivery, gst, platform, discount, tip, total;
  final bool couponOk;
  final String couponMsg;
  const Bill({this.items = 0, this.delivery = 0, this.gst = 0, this.platform = 0, this.discount = 0, this.tip = 0, this.total = 0, this.couponOk = false, this.couponMsg = ''});
}

class OrderLine {
  final String name, opts;
  final int qty, price;
  final bool nonVeg;
  const OrderLine(this.name, this.opts, this.qty, this.price, this.nonVeg);
}

class Rated {
  final int food, rider;
  final List<String> tags;
  final String comment;
  const Rated(this.food, this.rider, this.tags, this.comment);
}

class Order {
  final String id, rid, addr, method;
  final List<OrderLine> lines;
  final Bill bill;
  final DateTime placedAt;
  int stage;
  bool notified;
  Rated? rated;
  Order({required this.id, required this.rid, required this.lines, required this.bill, required this.addr, required this.method, required this.placedAt, this.stage = 0, this.notified = false, this.rated});
}

class Address {
  final String id;
  String label, line, name, phone;
  Address({required this.id, required this.label, required this.line, required this.name, required this.phone});
}

class AppNote {
  final String id, title, text, time;
  final IconData icon;
  final String? to;
  bool read;
  AppNote({required this.id, required this.icon, required this.title, required this.text, required this.time, this.read = false, this.to});
}

class Booking {
  final String id, name, date, time, who;
  final int guests;
  const Booking(this.id, this.name, this.date, this.time, this.guests, this.who);
}

class ChatMsg {
  final bool me;
  final String text, time;
  const ChatMsg(this.me, this.text, this.time);
}

class UserProfile {
  String name, email, phone;
  UserProfile(this.name, this.email, this.phone);
}

class Filters {
  String sort;
  List<String> cuisines;
  double maxCost;
  List<String> quick;
  Filters({this.sort = 'Relevance', List<String>? cuisines, this.maxCost = 1200, List<String>? quick}) : cuisines = cuisines ?? [], quick = quick ?? [];
  Filters copy() => Filters(sort: sort, cuisines: [...cuisines], maxCost: maxCost, quick: [...quick]);
  bool get active => sort != 'Relevance' || cuisines.isNotEmpty || maxCost < 1200;
}
