import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/repositories/customer_repository.dart';
import 'customer_detail_state.dart';

class CustomerDetailCubit extends Cubit<CustomerDetailState> {
  CustomerDetailCubit(this._repository) : super(const CustomerDetailState());

  final CustomerRepository _repository;

  Future<void> load(int id) async {
    emit(const CustomerDetailState());
    try {
      final customer = await _repository.fetchCustomer(id);
      if (isClosed) return;
      emit(
        CustomerDetailState(
          status: CustomerDetailStatus.success,
          customer: customer,
        ),
      );
    } on NetworkException catch (error) {
      if (isClosed) return;
      emit(
        CustomerDetailState(
          status: CustomerDetailStatus.failure,
          errorMessage: error.message,
          isOffline: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        CustomerDetailState(
          status: CustomerDetailStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const CustomerDetailState(
          status: CustomerDetailStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
}
