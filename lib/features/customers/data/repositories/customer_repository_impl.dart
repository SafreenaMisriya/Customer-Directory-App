import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_page.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_local_data_source.dart';
import '../datasources/customer_remote_data_source.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  const CustomerRepositoryImpl({
    required CustomerRemoteDataSource remote,
    required CustomerLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final CustomerRemoteDataSource _remote;
  final CustomerLocalDataSource _local;

  @override
  Future<CustomerPage> fetchCustomers({
    required int limit,
    required int skip,
  }) {
    return _remote.fetchCustomers(limit: limit, skip: skip);
  }

  @override
  Future<CustomerPage> searchCustomers({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _remote.searchCustomers(query: query, limit: limit, skip: skip);
  }

  @override
  Future<Customer> fetchCustomer(int id) => _remote.fetchCustomer(id);

  @override
  Future<void> cacheCustomers(List<Customer> customers) {
    return _local.cache(customers);
  }

  @override
  List<Customer> readCachedCustomers() => _local.read();
}
