import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_text_styles.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/modules/ticket/view/ticket_detail_screen.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:event_pass/shared/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final EventModel event;
  final String ticketId;
  final int ticketQuantity;
  final double subtotal;
  final double totalPaid;

  const PaymentSuccessScreen({
    super.key,
    required this.event,
    required this.ticketId,
    required this.ticketQuantity,
    required this.subtotal,
    required this.totalPaid,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  bool _isGeneratingInvoice = false;

  double get _fees => widget.totalPaid - widget.subtotal;

  String get _shortOrderId =>
      widget.ticketId.length >= 8
          ? '#${widget.ticketId.substring(0, 8).toUpperCase()}'
          : '#${widget.ticketId.toUpperCase()}';

  void _navigateToTicketDetail() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => TicketDetailScreen(ticketId: widget.ticketId),
      ),
      (route) => route.isFirst,
    );
  }

  Future<void> _downloadInvoice() async {
    setState(() => _isGeneratingInvoice = true);

    try {
      final doc = pw.Document();

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return pw.Padding(
              padding: const pw.EdgeInsets.all(32),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'EventPass',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('Invoice / Payment Receipt'),
                  pw.SizedBox(height: 24),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Order ID'),
                      pw.Text(
                        _shortOrderId,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Date'),
                      pw.Text(
                        DateFormat(
                          'MMM d, yyyy • h:mm a',
                        ).format(DateTime.now()),
                      ),
                    ],
                  ),
                  pw.Divider(),
                  pw.SizedBox(height: 12),
                  pw.Text(
                    widget.event.title,
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    DateFormat(
                      'EEEE, MMMM d, yyyy • h:mm a',
                    ).format(widget.event.startDate),
                  ),
                  pw.Text(widget.event.location),
                  pw.SizedBox(height: 24),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('${widget.ticketQuantity}x Premium Admission'),
                      pw.Text('\$${widget.subtotal.toStringAsFixed(2)}'),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Booking Fee & Taxes'),
                      pw.Text('\$${_fees.toStringAsFixed(2)}'),
                    ],
                  ),
                  pw.Divider(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Total Paid',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        '\$${widget.totalPaid.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 32),
                  pw.Text(
                    'Thank you for your purchase!',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      final bytes = await doc.save();

      if (!mounted) return;
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'invoice_${widget.ticketId}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat invoice: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingInvoice = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: CustomAppBar(
        leading: const SizedBox(),
        title: Text(
          "EventPass",
          style: AppTextStyles.title.copyWith(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppValues.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppValues.spaceXl),

              Container(
                height: 120,
                width: 120,
                decoration: const BoxDecoration(
                  color: AppColors.secondaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF00695C),
                  size: 60,
                ),
              ),
              const SizedBox(height: AppValues.spaceLg),

              Text(
                "Payment Successful!",
                style: AppTextStyles.title.copyWith(
                  fontSize: 24,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: AppValues.spaceXs),
              Text(
                "Your tickets are ready and waiting.",
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppValues.spaceXl),

              buildTicketReceipt(),

              const SizedBox(height: AppValues.spaceXl),

              ButtonPrimary(
                text: "View My Tickets",
                icon: Icons.local_activity_outlined,
                backgroundColor: AppColors.primaryDark,
                onPressed: _navigateToTicketDetail,
              ),
              const SizedBox(height: AppValues.spaceMd),

              // "Download Invoice" -- pakai ButtonPrimary yang sama, warna
              // dibalik (putih + border) biar tetap kebaca sebagai aksi
              // sekunder walau widget-nya sama.
              ButtonPrimary(
                text: "Download Invoice",
                icon: Icons.download,
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primaryDark,
                isLoading: _isGeneratingInvoice,
                onPressed: _downloadInvoice,
              ),

              const SizedBox(height: AppValues.spaceXl),

              Text(
                "A confirmation email has been sent to\nyour registered email address.",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySecondary.copyWith(height: 1.5),
              ),
              const SizedBox(height: AppValues.spaceLg),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTicketReceipt() {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppValues.radiusLg),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withOpacity(0.05),
                blurRadius: AppValues.elevationMd,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppValues.spaceLg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ORDER ID",
                      style: AppTextStyles.captionSemiBold.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      _shortOrderId,
                      style: AppTextStyles.bodySemiBold.copyWith(
                        color: AppColors.primaryDark,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 1),

              Padding(
                padding: const EdgeInsets.all(AppValues.spaceLg),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppValues.radiusMd),
                      child: Image.network(
                        widget.event.imageUrl,
                        height: 60,
                        width: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: AppValues.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.event.title,
                            style: AppTextStyles.bodyLgSemiBold.copyWith(
                              color: AppColors.primaryDark,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppValues.spaceXs),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: AppValues.iconSm,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat(
                                  'MMM d, yyyy • h:mm a',
                                ).format(widget.event.startDate),
                                style: AppTextStyles.bodySecondary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppValues.spaceXs,
                ),
                child: CustomPaint(
                  size: const Size(double.infinity, 1),
                  painter: DashedLinePainter(),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppValues.spaceLg),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${widget.ticketQuantity}x Premium Admission",
                          style: AppTextStyles.bodySecondary,
                        ),
                        Text(
                          "\$${widget.subtotal.toStringAsFixed(2)}",
                          style: AppTextStyles.bodySemiBold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.spaceSm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Booking Fee & Taxes",
                          style: AppTextStyles.bodySecondary,
                        ),
                        Text(
                          "\$${_fees.toStringAsFixed(2)}",
                          style: AppTextStyles.bodySemiBold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.spaceLg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total Paid",
                          style: AppTextStyles.title.copyWith(fontSize: 18),
                        ),
                        Text(
                          "\$${widget.totalPaid.toStringAsFixed(2)}",
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.primaryDark,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Positioned(
          left: -12,
          top: 175,
          child: Container(
            height: 24,
            width: 24,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border.withOpacity(0.5)),
            ),
          ),
        ),

        Positioned(
          right: -12,
          top: 175,
          child: Container(
            height: 24,
            width: 24,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border.withOpacity(0.5)),
            ),
          ),
        ),
      ],
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 6.0, dashSpace = 4.0, startX = 15.0;
    final paint =
        Paint()
          ..color = AppColors.border
          ..strokeWidth = 1.5;

    while (startX < size.width - 15.0) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
