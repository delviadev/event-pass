import 'dart:async';

import 'package:event_pass/modules/admin/repository/admin_repository.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  AdminCubit({AdminReportRepository? repository})
    : _repository = repository ?? AdminReportRepository(),
      super(const AdminInitial());

  final AdminReportRepository _repository;
  StreamSubscription? _subscription;

  void fetchReport() {
    emit(const AdminLoading());

    _subscription?.cancel();
    _subscription = _repository.getAllTickets().listen(
      (tickets) => emit(AdminLoaded(tickets)),
      onError: (error) => emit(AdminError(NetworkFailure.fromException(error))),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
