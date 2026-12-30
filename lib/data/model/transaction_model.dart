class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final String date;
  final bool isWithdrawal;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.isWithdrawal,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] ?? '',
      isWithdrawal: json['type'] == 'withdrawal', // أو حسب الـ Key من الباك إند
    );
  }
}