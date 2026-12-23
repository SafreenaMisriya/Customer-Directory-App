import 'package:equatable/equatable.dart';

import '../../domain/entities/customer.dart';

enum CustomerDetailStatus { loading, success, failure }

class CustomerDetailState extends Equatable {
  const CustomerDetailState({
    this.status = CustomerDetailStatus.loading,
    this.customer,
    this.errorMessage,
    this.isOffline = false,
  });

  final CustomerDetailStatus status;
  final Customer? customer;
  final String? errorMessage;
  final bool isOffline;

  @override
  List<Object?> get props => [status, customer, errorMessage, isOffline];
}
