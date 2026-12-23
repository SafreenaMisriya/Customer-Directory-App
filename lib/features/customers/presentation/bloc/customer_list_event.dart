import 'package:equatable/equatable.dart';

sealed class CustomerListEvent extends Equatable {
  const CustomerListEvent();

  @override
  List<Object?> get props => [];
}

class CustomerListStarted extends CustomerListEvent {
  const CustomerListStarted();
}

class CustomerListRefreshed extends CustomerListEvent {
  const CustomerListRefreshed();
}

class CustomerListLoadMore extends CustomerListEvent {
  const CustomerListLoadMore();
}

class CustomerSearchChanged extends CustomerListEvent {
  const CustomerSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
