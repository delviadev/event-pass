import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  String id;
  String title;
  String description;
  String location;
  DateTime startDate;
  DateTime endDate;
  num price;
  String imageUrl;
  String category;
  int quota;
  int ticketsSold;

  EventModel({
    this.id = '',
    this.title = '',
    this.description = '',
    this.location = '',
    DateTime? startDate,
    DateTime? endDate,
    this.price = 0,
    this.imageUrl = '',
    this.category = '',
    this.quota = 0,
    this.ticketsSold = 0,
  }) : startDate = startDate ?? DateTime.now(),
       endDate = endDate ?? DateTime.now();

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? '',
      startDate: _parseDate(json['startDate']),
      endDate: _parseDate(json['endDate']),
      price: json['price'] as num? ?? 0,
      imageUrl: json['imageUrl'] as String? ?? '',
      category: json['category'] as String? ?? '',
      quota: json['quota'] as int? ?? 0,
      ticketsSold: json['ticketsSold'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'location': location,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'quota': quota,
      'ticketsSold': ticketsSold,
    };
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    return DateTime.now();
  }

  bool get isOngoing =>
      DateTime.now().isAfter(startDate) && DateTime.now().isBefore(endDate);

  bool get isUpcoming => DateTime.now().isBefore(startDate);

  bool get isPast => DateTime.now().isAfter(endDate);

  bool get isSoldOut => ticketsSold >= quota;

  int get remainingQuota => (quota - ticketsSold).clamp(0, quota);
}
