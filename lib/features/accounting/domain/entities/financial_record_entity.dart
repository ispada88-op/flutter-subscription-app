enum TransactionType { income, expense }

class FinancialRecordEntity {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String currency;
  final String profile; // الخاصية الجديدة لتصنيف السجلات (بوفيه، منزل، مشروع)

  FinancialRecordEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
    required this.currency,
    this.profile = 'بوفيه', // قيمة افتراضية لحماية البيانات القديمة من الانهيار
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'date': date.toIso8601String(),
      'currency': currency,
      'profile': profile,
    };
  }

  factory FinancialRecordEntity.fromMap(Map<String, dynamic> map) {
    return FinancialRecordEntity(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      amount: map['amount']?.toDouble() ?? 0.0,
      type: map['type'] == 'expense' ? TransactionType.expense : TransactionType.income,
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      currency: map['currency'] ?? 'SAR',
      profile: map['profile'] ?? 'بوفيه',
    );
  }
}