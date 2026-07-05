import 'package:event_pass/modules/scan/repository/scan_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit({ScanRepository? repository})
    : _repository = repository ?? ScanRepository(),
      super(const ScanIdle());

  final ScanRepository _repository;

  Future<void> scanTicket(String qrData, {String? scannedBy}) async {
    if (state is ScanProcessing) return;

    emit(const ScanProcessing());

    final result = await _repository.checkInTicket(
      qrData,
      scannedBy: scannedBy,
    );

    emit(ScanResultReady(result));
  }

  void reset() {
    emit(const ScanIdle());
  }
}
