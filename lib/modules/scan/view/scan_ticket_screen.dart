import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/scan/bloc/scan_cubit.dart';
import 'package:event_pass/modules/scan/bloc/scan_result.dart';
import 'package:event_pass/modules/scan/bloc/scan_state.dart';
import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:event_pass/shared/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

class ScanTicketScreen extends StatelessWidget {
  const ScanTicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScanCubit(),
      child: const _ScanTicketScreenBody(),
    );
  }
}

class _ScanTicketScreenBody extends StatefulWidget {
  const _ScanTicketScreenBody();

  @override
  State<_ScanTicketScreenBody> createState() => _ScanTicketScreenBodyState();
}

class _ScanTicketScreenBodyState extends State<_ScanTicketScreenBody> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isPermissionDetermined = false;
  bool _hasPermission = false;
  bool _isTorchOn = false;

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
  }

  Future<void> _checkCameraPermission() async {
    final status = await Permission.camera.request();
    if (mounted) {
      setState(() {
        _hasPermission = status.isGranted;
        _isPermissionDetermined = true;
      });
    }
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _handleDetect(BarcodeCapture capture) {
    final cubit = context.read<ScanCubit>();

    // Kalau lagi processing/nampilin hasil sebelumnya, abaikan deteksi baru.
    if (cubit.state is! ScanIdle) return;

    final qrData = capture.barcodes.firstOrNull?.rawValue;
    if (qrData == null || qrData.isEmpty) return;

    _scannerController.stop();
    cubit.scanTicket(qrData);
  }

  Future<void> _showScanResultSheet(TicketScanResult result) async {
    await showModalBottomSheet(
      context: context,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScanResultSheet(result: result),
    );

    if (mounted) {
      context.read<ScanCubit>().reset();
      await _scannerController.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScanCubit, ScanState>(
      listener: (context, state) {
        if (state is ScanResultReady) {
          _showScanResultSheet(state.result);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: CustomAppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.primaryDark),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            "EventPass",
            style: AppTextStyles.title.copyWith(color: AppColors.primaryDark),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: AppValues.spaceLg),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppValues.radiusFull),
              ),
              child: Text(
                "Staff Mode",
                style: AppTextStyles.captionSemiBold.copyWith(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (!_isPermissionDetermined) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_hasPermission) {
      return _buildPermissionDeniedState();
    }

    return Stack(
      children: [
        MobileScanner(controller: _scannerController, onDetect: _handleDetect),

        CustomPaint(size: Size.infinite, painter: ScannerOverlayPainter()),

        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 60),

              BlocBuilder<ScanCubit, ScanState>(
                builder: (context, state) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(AppValues.radiusFull),
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                    child: Text(
                      state is ScanProcessing
                          ? "Memvalidasi tiket..."
                          : "Point camera at ticket QR code",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),

              const Spacer(),

              BlocBuilder<ScanCubit, ScanState>(
                builder: (context, state) {
                  if (state is! ScanProcessing) return const SizedBox.shrink();
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                },
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCircleButton(
                    icon: _isTorchOn ? Icons.flash_on : Icons.flash_off,
                    onPressed: () {
                      _scannerController.toggleTorch();
                      setState(() => _isTorchOn = !_isTorchOn);
                    },
                  ),
                  const SizedBox(width: 32),
                  _buildCircleButton(
                    icon: Icons.flip_camera_ios_outlined,
                    onPressed: () => _scannerController.switchCamera(),
                  ),
                  const SizedBox(width: 32),
                  _buildCircleButton(
                    icon: Icons.keyboard_outlined,
                    onPressed: () {
                      // TODO: Input resi manual (fallback kalau kamera gak jalan)
                    },
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionDeniedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppValues.spaceXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_alt_outlined,
              size: 80,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppValues.spaceLg),
            Text(
              "Camera Access Required",
              style: AppTextStyles.title.copyWith(fontSize: 20),
            ),
            const SizedBox(height: AppValues.spaceSm),
            Text(
              "Please allow camera access in your settings to scan tickets.",
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySecondary.copyWith(height: 1.5),
            ),
            const SizedBox(height: AppValues.spaceXl),
            ButtonPrimary(
              text: "Open Settings",
              backgroundColor: AppColors.primaryDark,
              onPressed: () => openAppSettings(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        height: 64,
        width: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.5),
          border: Border.all(color: Colors.white54, width: 1),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

class _ScanResultSheet extends StatelessWidget {
  const _ScanResultSheet({required this.result});

  final TicketScanResult result;

  @override
  Widget build(BuildContext context) {
    final (icon, color, title, subtitle, ticket) = _resolveContent();

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppValues.spaceLg,
        AppValues.spaceXl,
        AppValues.spaceLg,
        AppValues.spaceXl + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppValues.radiusLg),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 72,
            width: 72,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 40),
          ),
          const SizedBox(height: AppValues.spaceLg),
          Text(
            title,
            style: AppTextStyles.title.copyWith(color: color, fontSize: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppValues.spaceXs),
          Text(
            subtitle,
            style: AppTextStyles.bodySecondary,
            textAlign: TextAlign.center,
          ),
          if (ticket != null) ...[
            const SizedBox(height: AppValues.spaceLg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppValues.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppValues.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.eventName ?? '-',
                    style: AppTextStyles.bodyLgSemiBold,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Holder: ${ticket.attendeeName ?? '-'}",
                    style: AppTextStyles.bodySecondary,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppValues.spaceLg),
          ButtonPrimary(
            text: "Scan next ticket",
            backgroundColor: AppColors.primaryDark,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  (IconData, Color, String, String, TicketModel?) _resolveContent() {
    return switch (result) {
      TicketScanValid(:final ticket) => (
        Icons.check_circle,
        AppColors.ticketValid,
        "Ticket Valid",
        "Tiket berhasil divalidasi, silakan persilakan masuk.",
        ticket,
      ),
      TicketScanAlreadyUsed(:final ticket) => (
        Icons.warning_amber_rounded,
        AppColors.warning,
        "Already Used",
        "Tiket ini sudah pernah check-in sebelumnya.",
        ticket,
      ),
      TicketScanCancelled(:final ticket) => (
        Icons.block,
        AppColors.error,
        "Ticket Cancelled",
        "Tiket ini sudah dibatalkan, tidak bisa dipakai masuk.",
        ticket,
      ),
      TicketScanNotFound() => (
        Icons.help_outline,
        AppColors.error,
        "Ticket Not Found",
        "QR code ini bukan tiket yang valid di sistem kami.",
        null,
      ),
      TicketScanError(:final failure) => (
        Icons.error_outline,
        AppColors.error,
        "Something Went Wrong",
        failure.message,
        null,
      ),
    };
  }
}

class ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = Colors.black.withOpacity(0.65);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    const double cutoutSize = 250.0;

    final Offset center = Offset(size.width / 2, size.height / 2);

    final cutoutRect = Rect.fromCenter(
      center: center,
      width: cutoutSize,
      height: cutoutSize,
    );

    final path =
        Path()
          ..addRect(rect)
          ..addRRect(
            RRect.fromRectAndRadius(cutoutRect, const Radius.circular(16)),
          )
          ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, backgroundPaint);

    final cornerPaint =
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;

    const double cornerLength = 40.0;

    canvas.drawPath(
      Path()
        ..moveTo(cutoutRect.left, cutoutRect.top + cornerLength)
        ..lineTo(cutoutRect.left, cutoutRect.top)
        ..lineTo(cutoutRect.left + cornerLength, cutoutRect.top),
      cornerPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(cutoutRect.right - cornerLength, cutoutRect.top)
        ..lineTo(cutoutRect.right, cutoutRect.top)
        ..lineTo(cutoutRect.right, cutoutRect.top + cornerLength),
      cornerPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(cutoutRect.left, cutoutRect.bottom - cornerLength)
        ..lineTo(cutoutRect.left, cutoutRect.bottom)
        ..lineTo(cutoutRect.left + cornerLength, cutoutRect.bottom),
      cornerPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(cutoutRect.right - cornerLength, cutoutRect.bottom)
        ..lineTo(cutoutRect.right, cutoutRect.bottom)
        ..lineTo(cutoutRect.right, cutoutRect.bottom - cornerLength),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
