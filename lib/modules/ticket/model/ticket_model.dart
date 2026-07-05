import 'package:cloud_firestore/cloud_firestore.dart';

class TicketModel {
  TicketModel({
    this.id,
    this.eventName,
    this.imageUrl,
    this.location,
    this.eventDate,
    this.userId,
    this.attendeeName,
    this.quantity,
    this.totalPrice,
    this.status,
    this.qrCodeData,
    this.purchaseDate,
    this.eventId,
  });

  String? id;
  String? eventName;
  String? imageUrl;
  String? location;
  DateTime? eventDate;
  String? userId;
  String? attendeeName;
  int? quantity;
  double? totalPrice;
  String? status;
  String? qrCodeData;
  DateTime? purchaseDate;
  String? eventId;

  bool get isActive => status == 'active';
  bool get isUsed => status == 'used';

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'],
      eventName: json['eventName'],
      imageUrl: json['imageUrl'],
      location: json['location'],
      eventDate:
          json['eventDate'] != null
              ? (json['eventDate'] as Timestamp).toDate()
              : null,
      userId: json['userId'],
      attendeeName: json['attendeeName'],
      quantity: json['quantity']?.toInt(),
      totalPrice: json['totalPrice']?.toDouble(),
      status: json['status'],
      qrCodeData: json['qrCodeData'],
      purchaseDate:
          json['purchaseDate'] != null
              ? (json['purchaseDate'] as Timestamp).toDate()
              : null,
      eventId: json['eventId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventName': eventName,
      'imageUrl': imageUrl,
      'location': location,
      'eventDate': eventDate != null ? Timestamp.fromDate(eventDate!) : null,
      'userId': userId,
      'attendeeName': attendeeName,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'status': status,
      'qrCodeData': qrCodeData,
      'purchaseDate':
          purchaseDate != null ? Timestamp.fromDate(purchaseDate!) : null,
      'eventId': eventId,
    };
  }
}
