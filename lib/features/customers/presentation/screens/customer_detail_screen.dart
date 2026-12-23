import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import '../cubit/customer_detail_cubit.dart';
import '../cubit/customer_detail_state.dart';
import '../widgets/customer_avatar.dart';
import '../widgets/info_tile.dart';
import '../widgets/status_message.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final int customerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CustomerDetailCubit(
        context.read<CustomerRepository>(),
      )..load(customerId),
      child: CustomerDetailView(customerId: customerId, showAppBar: true),
    );
  }
}

class CustomerDetailPane extends StatelessWidget {
  const CustomerDetailPane({super.key, required this.customerId});

  final int customerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(customerId),
      create: (context) => CustomerDetailCubit(
        context.read<CustomerRepository>(),
      )..load(customerId),
      child: CustomerDetailView(customerId: customerId),
    );
  }
}

class CustomerDetailView extends StatelessWidget {
  const CustomerDetailView({
    super.key,
    required this.customerId,
    this.showAppBar = false,
  });

  final int customerId;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<CustomerDetailCubit, CustomerDetailState>(
      builder: (context, state) {
        return switch (state.status) {
          CustomerDetailStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          CustomerDetailStatus.failure => _scrollable(
            StatusMessage(
              icon: state.isOffline ? Icons.wifi_off : Icons.error_outline,
              title: state.isOffline ? 'No internet connection' : 'Could not load customer',
              message: state.errorMessage ?? 'Something went wrong. Please try again.',
              action: FilledButton(
                onPressed: () => context.read<CustomerDetailCubit>().load(customerId),
                child: const Text('Retry'),
              ),
            ),
          ),
          CustomerDetailStatus.success => _DetailBody(customer: state.customer!),
        };
      },
    );

    if (!showAppBar) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Customer')),
      body: body,
    );
  }

  Widget _scrollable(Widget child) {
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

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        Center(
          child: CustomerAvatar(
            imageUrl: customer.imageUrl,
            initials: customer.initials,
            radius: 48,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          customer.fullName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        SelectableText(
          customer.email.isEmpty ? 'No email' : customer.email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        Card(
          child: Column(
            children: [
              InfoTile(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: customer.phone,
              ),
              const Divider(height: 1),
              InfoTile(
                icon: Icons.work_outline,
                label: 'Job title',
                value: customer.jobTitle,
              ),
              const Divider(height: 1),
              InfoTile(
                icon: Icons.business_outlined,
                label: 'Company',
                value: customer.companyName,
              ),
              const Divider(height: 1),
              InfoTile(
                icon: Icons.location_on_outlined,
                label: 'Address',
                value: customer.address,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
