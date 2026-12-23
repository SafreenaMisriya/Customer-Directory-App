import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/theme_cubit.dart';
import '../../domain/entities/customer.dart';
import '../bloc/customer_list_bloc.dart';
import '../bloc/customer_list_event.dart';
import '../bloc/customer_list_state.dart';
import '../widgets/customer_card.dart';
import '../widgets/status_message.dart';
import 'customer_detail_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  int? _selectedId;

  static const _wideBreakpoint = 900.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreIfNeeded);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadMoreIfNeeded() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 280) {
      context.read<CustomerListBloc>().add(const CustomerListLoadMore());
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<CustomerListBloc>();
    if (bloc.state.isRefreshing) return;

    final done = Completer<void>();
    var started = false;
    final subscription = bloc.stream.listen((state) {
      if (state.isRefreshing) started = true;
      if (started && !state.isRefreshing && !done.isCompleted) {
        done.complete();
      }
    });
    bloc.add(const CustomerListRefreshed());
    try {
      await done.future.timeout(const Duration(seconds: 20));
    } on TimeoutException {
      // Let the indicator dismiss even if the request hangs.
    } finally {
      await subscription.cancel();
    }
  }

  void _openCustomer(Customer customer, {required bool wide}) {
    if (wide) {
      setState(() => _selectedId = customer.id);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(customerId: customer.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => context.read<ThemeCubit>().toggle(
              MediaQuery.platformBrightnessOf(context),
            ),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: BlocConsumer<CustomerListBloc, CustomerListState>(
        listenWhen: (previous, current) =>
            (current.refreshError != null &&
                current.refreshError != previous.refreshError) ||
            (current.loadMoreError != null &&
                current.loadMoreError != previous.loadMoreError) ||
            current.customers.length != previous.customers.length,
        listener: (context, state) {
          final message = state.refreshError ?? state.loadMoreError;
          if (message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          }
          if (state.hasMore && !state.isLoadingMore && !state.isRefreshing) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || !_scrollController.hasClients) return;
              if (_scrollController.position.maxScrollExtent <= 0) {
                context.read<CustomerListBloc>().add(const CustomerListLoadMore());
              }
            });
          }
        },
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= _wideBreakpoint;
              final list = _CustomerListColumn(
                state: state,
                searchController: _searchController,
                scrollController: _scrollController,
                selectedId: wide ? _selectedId : null,
                onQueryChanged: (value) {
                  setState(() {});
                  context.read<CustomerListBloc>().add(CustomerSearchChanged(value));
                },
                onClear: () {
                  _searchController.clear();
                  setState(() {});
                  context.read<CustomerListBloc>().add(const CustomerSearchChanged(''));
                },
                onRefresh: _onRefresh,
                onRetry: () => context.read<CustomerListBloc>().add(
                  const CustomerListRefreshed(),
                ),
                onCustomerTap: (customer) => _openCustomer(customer, wide: wide),
              );

              if (!wide) return list;

              return Row(
                children: [
                  SizedBox(width: 420, child: list),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: _selectedId == null
                        ? const StatusMessage(
                            icon: Icons.person_search_outlined,
                            title: 'Select a customer',
                            message: 'Choose someone from the list to see their phone, address, company, and job title.',
                          )
                        : CustomerDetailPane(customerId: _selectedId!),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _CustomerListColumn extends StatelessWidget {
  const _CustomerListColumn({
    required this.state,
    required this.searchController,
    required this.scrollController,
    required this.selectedId,
    required this.onQueryChanged,
    required this.onClear,
    required this.onRefresh,
    required this.onRetry,
    required this.onCustomerTap,
  });

  final CustomerListState state;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final int? selectedId;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final ValueChanged<Customer> onCustomerTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            key: const Key('searchField'),
            controller: searchController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by name',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: onClear,
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        if (state.isOffline)
          Material(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.wifi_off, color: scheme.onErrorContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      state.errorMessage ??
                          'You are offline. Showing saved customers.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                  TextButton(onPressed: onRetry, child: const Text('Retry')),
                ],
              ),
            ),
          ),
        if (state.isRefreshing && state.customers.isNotEmpty)
          const LinearProgressIndicator(minHeight: 2),
        if (state.customers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text(
              state.isSearching
                  ? '${state.total} results for "${state.query}"'
                  : '${state.customers.length} of ${state.total} customers',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: _ListBody(
              state: state,
              controller: scrollController,
              selectedId: selectedId,
              onRetry: onRetry,
              onCustomerTap: onCustomerTap,
            ),
          ),
        ),
      ],
    );
  }
}

class _ListBody extends StatelessWidget {
  const _ListBody({
    required this.state,
    required this.controller,
    required this.selectedId,
    required this.onRetry,
    required this.onCustomerTap,
  });

  final CustomerListState state;
  final ScrollController controller;
  final int? selectedId;
  final VoidCallback onRetry;
  final ValueChanged<Customer> onCustomerTap;

  @override
  Widget build(BuildContext context) {
    if (state.status == CustomerListStatus.loading && state.customers.isEmpty) {
      return const _FillScroll(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.status == CustomerListStatus.failure && state.customers.isEmpty) {
      return _FillScroll(
        child: StatusMessage(
          icon: state.isOffline ? Icons.wifi_off : Icons.error_outline,
          title: state.isOffline ? 'No internet connection' : 'Something went wrong',
          message: state.errorMessage ?? 'Please try again.',
          action: FilledButton(
            key: const Key('retryButton'),
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ),
      );
    }

    if (state.customers.isEmpty) {
      return _FillScroll(
        child: StatusMessage(
          icon: Icons.search_off,
          title: state.isSearching ? 'No matches' : 'No customers',
          message: state.isSearching
              ? 'No customers found for "${state.query}".'
              : 'The directory is empty.',
        ),
      );
    }

    return ListView.separated(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: state.customers.length + (state.isLoadingMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index >= state.customers.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final customer = state.customers[index];
        return CustomerCard(
          key: ValueKey(customer.id),
          customer: customer,
          selected: customer.id == selectedId,
          onTap: () => onCustomerTap(customer),
        );
      },
    );
  }
}

class _FillScroll extends StatelessWidget {
  const _FillScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: constraints.maxHeight, child: child),
          ],
        );
      },
    );
  }
}
