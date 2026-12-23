import 'package:equatable/equatable.dart';

import '../../domain/entities/customer.dart';

enum CustomerListStatus { initial, loading, success, failure }

class CustomerListState extends Equatable {
  const CustomerListState({
    this.status = CustomerListStatus.initial,
    this.customers = const [],
    this.query = '',
    this.skip = 0,
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.isOffline = false,
    this.errorMessage,
    this.refreshError,
    this.loadMoreError,
  });

  final CustomerListStatus status;
  final List<Customer> customers;
  final String query;
  final int skip;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final bool isOffline;
  final String? errorMessage;
  final String? refreshError;
  final String? loadMoreError;

  bool get isSearching => query.isNotEmpty;

  CustomerListState copyWith({
    CustomerListStatus? status,
    List<Customer>? customers,
    String? query,
    int? skip,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    bool? isOffline,
    String? errorMessage,
    String? refreshError,
    String? loadMoreError,
    bool clearError = false,
    bool clearRefreshError = false,
    bool clearLoadMoreError = false,
  }) {
    return CustomerListState(
      status: status ?? this.status,
      customers: customers ?? this.customers,
      query: query ?? this.query,
      skip: skip ?? this.skip,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      refreshError: clearRefreshError
          ? null
          : refreshError ?? this.refreshError,
      loadMoreError: clearLoadMoreError
          ? null
          : loadMoreError ?? this.loadMoreError,
    );
  }

  @override
  List<Object?> get props => [
    status,
    customers,
    query,
    skip,
    total,
    hasMore,
    isLoadingMore,
    isRefreshing,
    isOffline,
    errorMessage,
    refreshError,
    loadMoreError,
  ];
}
