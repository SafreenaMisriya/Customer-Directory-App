import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import 'customer_list_event.dart';
import 'customer_list_state.dart';

class CustomerListBloc extends Bloc<CustomerListEvent, CustomerListState> {
  CustomerListBloc(this._repository) : super(const CustomerListState()) {
    on<CustomerListStarted>(_onStarted);
    on<CustomerListRefreshed>(_onRefreshed);
    on<CustomerListLoadMore>(_onLoadMore);
    on<CustomerSearchChanged>(
      _onSearchChanged,
      transformer: restartable(),
    );
  }

  final CustomerRepository _repository;

  static const pageSize = 20;
  static const debounceDuration = Duration(milliseconds: 400);

  int _generation = 0;

  Future<void> _onStarted(
    CustomerListStarted event,
    Emitter<CustomerListState> emit,
  ) {
    return _fetch(emit, refresh: true, query: '');
  }

  Future<void> _onRefreshed(
    CustomerListRefreshed event,
    Emitter<CustomerListState> emit,
  ) {
    return _fetch(emit, refresh: true, query: state.query);
  }

  Future<void> _onLoadMore(
    CustomerListLoadMore event,
    Emitter<CustomerListState> emit,
  ) {
    if (state.isLoadingMore || state.isRefreshing || !state.hasMore) {
      return Future.value();
    }
    if (state.status != CustomerListStatus.success) return Future.value();
    return _fetch(emit, refresh: false, query: state.query);
  }

  Future<void> _onSearchChanged(
    CustomerSearchChanged event,
    Emitter<CustomerListState> emit,
  ) async {
    final query = event.query.trim();
    await Future<void>.delayed(debounceDuration);
    if (emit.isDone || isClosed) return;
    if (query == state.query && state.status == CustomerListStatus.success) {
      return;
    }
    await _fetch(emit, refresh: true, query: query);
  }

  Future<void> _fetch(
    Emitter<CustomerListState> emit, {
    required bool refresh,
    required String query,
  }) async {
    final generation = ++_generation;
    final skip = refresh ? 0 : state.skip;

    if (refresh) {
      final replacing = query != state.query;
      emit(
        state.copyWith(
          query: query,
          status: replacing || state.customers.isEmpty
              ? CustomerListStatus.loading
              : state.status,
          customers: replacing ? const [] : state.customers,
          skip: replacing ? 0 : state.skip,
          total: replacing ? 0 : state.total,
          hasMore: replacing ? false : state.hasMore,
          isRefreshing: true,
          isLoadingMore: false,
          isOffline: false,
          clearError: true,
          clearRefreshError: true,
          clearLoadMoreError: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isLoadingMore: true,
          clearLoadMoreError: true,
        ),
      );
    }

    try {
      final page = query.isEmpty
          ? await _repository.fetchCustomers(limit: pageSize, skip: skip)
          : await _repository.searchCustomers(
              query: query,
              limit: pageSize,
              skip: skip,
            );
      if (_isStale(emit, generation)) return;

      final customers = refresh
          ? page.customers
          : _append(state.customers, page.customers);
      final nextSkip = page.skip + page.customers.length;
      final hasMore = page.customers.isNotEmpty && customers.length < page.total;

      if (query.isEmpty) {
        try {
          await _repository.cacheCustomers(customers);
        } catch (_) {
          // A cache write should not hide a successful response.
        }
        if (_isStale(emit, generation)) return;
      }

      emit(
        state.copyWith(
          status: CustomerListStatus.success,
          customers: customers,
          query: query,
          skip: nextSkip,
          total: page.total,
          hasMore: hasMore,
          isLoadingMore: false,
          isRefreshing: false,
          isOffline: false,
          clearError: true,
          clearRefreshError: true,
          clearLoadMoreError: true,
        ),
      );
    } on NetworkException catch (error) {
      await _fail(
        emit,
        generation: generation,
        refresh: refresh,
        query: query,
        message: error.message,
        offline: true,
      );
    } on AppException catch (error) {
      await _fail(
        emit,
        generation: generation,
        refresh: refresh,
        query: query,
        message: error.message,
        offline: false,
      );
    } catch (_) {
      await _fail(
        emit,
        generation: generation,
        refresh: refresh,
        query: query,
        message: 'Something went wrong. Please try again.',
        offline: false,
      );
    }
  }

  Future<void> _fail(
    Emitter<CustomerListState> emit, {
    required int generation,
    required bool refresh,
    required String query,
    required String message,
    required bool offline,
  }) async {
    if (_isStale(emit, generation)) return;

    if (!refresh) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          isRefreshing: false,
          loadMoreError: message,
        ),
      );
      return;
    }

    if (query == state.query && state.customers.isNotEmpty) {
      emit(
        state.copyWith(
          isRefreshing: false,
          status: CustomerListStatus.success,
          isOffline: offline,
          errorMessage: offline ? message : null,
          refreshError: offline ? null : message,
          clearError: !offline,
          clearRefreshError: offline,
        ),
      );
      return;
    }

    if (offline && query.isEmpty) {
      final cached = _repository.readCachedCustomers();
      if (cached.isNotEmpty) {
        emit(
          state.copyWith(
            status: CustomerListStatus.success,
            customers: cached,
            query: '',
            skip: cached.length,
            total: cached.length,
            hasMore: false,
            isLoadingMore: false,
            isRefreshing: false,
            isOffline: true,
            errorMessage: message,
            clearRefreshError: true,
            clearLoadMoreError: true,
          ),
        );
        return;
      }
    }

    emit(
      state.copyWith(
        status: CustomerListStatus.failure,
        query: query,
        customers: const [],
        skip: 0,
        total: 0,
        hasMore: false,
        isLoadingMore: false,
        isRefreshing: false,
        isOffline: offline,
        errorMessage: message,
        clearRefreshError: true,
        clearLoadMoreError: true,
      ),
    );
  }

  bool _isStale(Emitter<CustomerListState> emit, int generation) {
    return emit.isDone || isClosed || generation != _generation;
  }

  List<Customer> _append(List<Customer> current, List<Customer> incoming) {
    final ids = current.map((customer) => customer.id).toSet();
    return [
      ...current,
      ...incoming.where((customer) => ids.add(customer.id)),
    ];
  }
}
