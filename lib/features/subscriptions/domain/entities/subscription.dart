class Subscription {
  final String id;
  final String name;
  final double price;
  final String currency;
  final String billingCycle;

  Subscription({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.billingCycle,
  });
}