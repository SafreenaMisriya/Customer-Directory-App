import '../../../../core/network/api_client.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_page.dart';
import '../models/customer_model.dart';

class CustomerRemoteDataSource {
  const CustomerRemoteDataSource(this._client);

  final ApiClient _client;

  Future<CustomerPage> fetchCustomers({
    required int limit,
    required int skip,
  }) {
    return _page('/users?limit=$limit&skip=$skip');
  }

  Future<CustomerPage> searchCustomers({
    required String query,
    required int limit,
    required int skip,
  }) {
    final encoded = Uri.encodeQueryComponent(query);
    return _page('/users/search?q=$encoded&limit=$limit&skip=$skip');
  }

  Future<Customer> fetchCustomer(int id) async {
    final json = await _client.get('/users/$id');
    return CustomerModel.fromJson(json);
  }

  Future<CustomerPage> _page(String path) async {
    final json = await _client.get(path);
    return CustomerModel.pageFromJson(json);
  }
}
