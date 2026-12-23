import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/customers/data/datasources/customer_local_data_source.dart';
import 'features/customers/data/datasources/customer_remote_data_source.dart';
import 'features/customers/data/repositories/customer_repository_impl.dart';
import 'features/customers/domain/repositories/customer_repository.dart';
import 'features/customers/presentation/bloc/customer_list_bloc.dart';
import 'features/customers/presentation/bloc/customer_list_event.dart';
import 'features/customers/presentation/screens/customer_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final repository = CustomerRepositoryImpl(
    remote: CustomerRemoteDataSource(HttpApiClient()),
    local: CustomerLocalDataSource(preferences),
  );
  runApp(CustomerDirectoryApp(repository: repository));
}

class CustomerDirectoryApp extends StatelessWidget {
  const CustomerDirectoryApp({super.key, required this.repository});

  final CustomerRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<CustomerRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => ThemeCubit(),
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'Customer Directory',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: BlocProvider(
                create: (_) =>
                    CustomerListBloc(repository)..add(const CustomerListStarted()),
                child: const CustomerListScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}
