import '../entities/customer.dart';
import '../entities/customer_page.dart';

/// Directory data the UI is allowed to ask for.
abstract class CustomerRepository {
  Future<CustomerPage> fetchCustomers({required int limit, required int skip});

  Future<CustomerPage> searchCustomers({
    required String query,
    required int limit,
    required int skip,
  });

  Future<Customer> fetchCustomer(int id);

  Future<void> cacheCustomers(List<Customer> customers);

  List<Customer> readCachedCustomers();
}
