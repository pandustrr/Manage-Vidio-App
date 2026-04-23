import 'package:intl/intl.dart';

class VideoProject {
  final String id;
  final String ownerId; // Link to UserModel.username
  final String title;
  final int quantity;
  final int rate;
  final String scriptSentDay;
  final String scriptSentDate;
  final String videoDoneDay;
  final String videoDoneDate;
  final String videoDoneTime;

  VideoProject({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.quantity,
    required this.rate,
    required this.scriptSentDay,
    required this.scriptSentDate,
    required this.videoDoneDay,
    required this.videoDoneDate,
    this.videoDoneTime = "",
  });

  int get totalPrice => quantity * rate;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'quantity': quantity,
      'rate': rate,
      'scriptSentDay': scriptSentDay,
      'scriptSentDate': scriptSentDate,
      'videoDoneDay': videoDoneDay,
      'videoDoneDate': videoDoneDate,
      'videoDoneTime': videoDoneTime,
    };
  }

  factory VideoProject.fromMap(Map<dynamic, dynamic> map) {
    return VideoProject(
      id: map['id'] ?? '',
      ownerId: map['ownerId'] ?? '',
      title: map['title'] ?? '',
      quantity: map['quantity'] ?? 0,
      rate: map['rate'] ?? 0,
      scriptSentDay: map['scriptSentDay'] ?? '',
      scriptSentDate: map['scriptSentDate'] ?? '',
      videoDoneDay: map['videoDoneDay'] ?? '',
      videoDoneDate: map['videoDoneDate'] ?? '',
      videoDoneTime: map['videoDoneTime'] ?? '',
    );
  }

  String get formattedTotalPrice {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(totalPrice);
  }

  String get formattedRate {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(rate);
  }
}
