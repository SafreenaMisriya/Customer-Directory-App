import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_page.dart';

class CustomerModel {
  const CustomerModel._();

  static Customer fromJson(Map<String, dynamic> json) {
    final company = json['company'];
    final companyMap = company is Map<String, dynamic> ? company : null;

    return Customer(
      id: (json['id'] as num?)?.toInt() ?? 0,
      firstName: _text(json['firstName']),
      lastName: _text(json['lastName']),
      email: _text(json['email']),
      phone: _text(json['phone']),
      imageUrl: _text(json['image']),
      address: _text(json['formattedAddress']).isNotEmpty
          ? _text(json['formattedAddress'])
          : _formatAddress(json['address']),
      companyName: _text(json['companyName']).isNotEmpty
          ? _text(json['companyName'])
          : _text(companyMap?['name']),
      jobTitle: _text(json['jobTitle']).isNotEmpty
          ? _text(json['jobTitle'])
          : _text(companyMap?['title']),
    );
  }

  static Map<String, dynamic> toCacheJson(Customer customer) {
    return {
      'id': customer.id,
      'firstName': customer.firstName,
      'lastName': customer.lastName,
      'email': customer.email,
      'phone': customer.phone,
      'image': customer.imageUrl,
      'formattedAddress': customer.address,
      'companyName': customer.companyName,
      'jobTitle': customer.jobTitle,
    };
  }

  static CustomerPage pageFromJson(Map<String, dynamic> json) {
    final rawUsers = json['users'];
    final customers = rawUsers is List
        ? rawUsers
              .whereType<Map<String, dynamic>>()
              .map(fromJson)
              .toList(growable: false)
        : const <Customer>[];

    return CustomerPage(
      customers: customers,
      total: (json['total'] as num?)?.toInt() ?? customers.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? customers.length,
    );
  }

  static String _formatAddress(Object? value) {
    if (value is! Map) return '';
    final address = Map<String, dynamic>.from(value);
    return [
      address['address'],
      address['city'],
      address['state'],
      address['postalCode'],
      address['country'],
    ].whereType<String>().map((part) => part.trim()).where((part) => part.isNotEmpty).join(', ');
  }

  static String _text(Object? value) => value is String ? value.trim() : '';
}
