import 'package:equatable/equatable.dart';

import 'customer.dart';

class CustomerPage extends Equatable {
  const CustomerPage({
    required this.customers,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Customer> customers;
  final int total;
  final int skip;
  final int limit;

  @override
  List<Object?> get props => [customers, total, skip, limit];
}
