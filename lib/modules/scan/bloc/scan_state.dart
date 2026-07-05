import 'package:event_pass/modules/scan/bloc/scan_result.dart';

sealed class ScanState {
  const ScanState();
}

class ScanIdle extends ScanState {
  const ScanIdle();
}

class ScanProcessing extends ScanState {
  const ScanProcessing();
}

class ScanResultReady extends ScanState {
  const ScanResultReady(this.result);

  final TicketScanResult result;
}
