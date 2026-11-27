import 'package:equatable/equatable.dart';

/// One product in the store catalog. Immutable + Equatable:
/// two Product objects with the same fields are "equal" (==).
class Product extends Equatable {
  final int id;
  final String name;
  final String category;
  final int price; // tenge

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
  });

  @override
  List<Object?> get props => [id, name, category, price];
}
