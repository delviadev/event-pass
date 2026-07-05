import 'package:event_pass/core/constants/app_colors.dart';
import 'package:event_pass/core/constants/app_values.dart';
import 'package:event_pass/modules/checkout/view/checkout_screen.dart';
import 'package:event_pass/modules/event/bloc/event_detail_cubit.dart';
import 'package:event_pass/modules/event/bloc/event_detail_state.dart';
import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/modules/event/repository/event_repository.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:event_pass/shared/widgets/button_primary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EventDetailScreen extends StatelessWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) =>
              EventDetailCubit(EventRepository())..fetchEventDetail(event.id),
      child: _EventDetailScreenBody(initialEvent: event),
    );
  }
}

class _EventDetailScreenBody extends StatefulWidget {
  final EventModel initialEvent;

  const _EventDetailScreenBody({required this.initialEvent});

  @override
  State<_EventDetailScreenBody> createState() => _EventDetailScreenBodyState();
}

class _EventDetailScreenBodyState extends State<_EventDetailScreenBody> {
  final EventRepository _eventRepository = EventRepository();

  int _ticketQuantity = 1;
  bool _isValidating = false;

  Future<void> _handleBuyTicket(EventModel currentEvent) async {
    setState(() => _isValidating = true);

    try {
      final freshEvent = await _eventRepository.getEventById(currentEvent.id);

      if (freshEvent == null) {
        _showError('Event ini sudah tidak tersedia.');
        return;
      }

      if (freshEvent.remainingQuota < _ticketQuantity) {
        _showError(
          freshEvent.isSoldOut
              ? 'Maaf, tiket untuk event ini sudah habis.'
              : 'Sisa tiket tinggal ${freshEvent.remainingQuota}, kurangi jumlah tiket kamu.',
        );
        return;
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => CheckoutScreen(
                event: freshEvent,
                ticketQuantity: _ticketQuantity,
                ticketPrice: freshEvent.price.toDouble(),
              ),
        ),
      );
    } catch (e) {
      _showError(NetworkFailure.fromException(e).message);
    } finally {
      if (mounted) setState(() => _isValidating = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "EventPass",
          style: TextStyle(
            color: AppColors.primary,
            fontSize: AppValues.fontTitle,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocConsumer<EventDetailCubit, EventDetailState>(
        listener: (context, state) {
          if (state is EventDetailError) {
            _showError(state.failure.message);
          }
        },
        builder: (context, state) {
          final currentEvent =
              state is EventDetailLoaded ? state.event : widget.initialEvent;

          final ticketPrice = currentEvent.price.toDouble();

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Stack(
                    children: [
                      buildImageHeader(currentEvent),
                      Container(
                        margin: const EdgeInsets.only(top: 260),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppValues.spaceLg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildInfoCard(currentEvent),
                            const SizedBox(height: AppValues.spaceLg),
                            buildAboutSection(currentEvent),
                            const SizedBox(height: AppValues.spaceLg),
                            buildTicketPriceCard(currentEvent, ticketPrice),
                            const SizedBox(height: AppValues.spaceLg),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              buildBottomBar(currentEvent, ticketPrice),
            ],
          );
        },
      ),
    );
  }

  Widget buildImageHeader(EventModel event) {
    return Stack(
      children: [
        SizedBox(
          height: 320,
          width: double.infinity,
          child: Image.network(
            event.imageUrl,
            fit: BoxFit.cover,
            errorBuilder:
                (context, error, stackTrace) => Container(
                  color: AppColors.border,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: AppColors.textMuted,
                    size: 50,
                  ),
                ),
          ),
        ),
        Container(
          height: 320,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
              stops: const [0.3, 1.0],
            ),
          ),
        ),
        Positioned(
          bottom: 80,
          left: AppValues.spaceLg,
          right: AppValues.spaceLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppValues.spaceSm,
                  vertical: AppValues.spaceXxs,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(AppValues.radiusFull),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars,
                      color: Color(0xFF00838F),
                      size: AppValues.iconSm,
                    ),
                    SizedBox(width: AppValues.spaceXxs),
                    Text(
                      "FEATURED EVENT",
                      style: TextStyle(
                        fontSize: AppValues.fontCaption,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00838F),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppValues.spaceXs),
              Text(
                event.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildInfoCard(EventModel event) {
    return Container(
      padding: const EdgeInsets.all(AppValues.spaceLg),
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
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(AppValues.radiusSm),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('MMM').format(event.startDate).toUpperCase(),
                      style: const TextStyle(
                        fontSize: AppValues.fontCaption,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      DateFormat('d').format(event.startDate),
                      style: const TextStyle(
                        fontSize: AppValues.fontBodyLg,
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppValues.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE, MMMM d, yyyy').format(event.startDate),
                      style: const TextStyle(
                        fontSize: AppValues.fontBodyLg,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateFormat('HH:mm').format(event.startDate)} - '
                      '${DateFormat('HH:mm').format(event.endDate)}',
                      style: const TextStyle(
                        fontSize: AppValues.fontBody,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppValues.spaceLg),
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.infoBg,
                  borderRadius: BorderRadius.circular(AppValues.radiusSm),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: AppValues.spaceMd),
              Expanded(
                child: Text(
                  event.location,
                  style: const TextStyle(
                    fontSize: AppValues.fontBodyLg,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppValues.spaceLg),
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppValues.radiusMd),
                child: Image.network(
                  'https://media.wired.com/photos/59269cd37034dc5f91bec0f1/master/pass/GoogleMapTA.jpg',
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppValues.spaceSm),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppValues.spaceSm,
                    vertical: AppValues.spaceXxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppValues.radiusSm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "OPEN MAPS",
                        style: TextStyle(
                          fontSize: AppValues.fontCaption,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildAboutSection(EventModel event) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "About Event",
          style: TextStyle(
            fontSize: AppValues.fontSubtitle,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: AppValues.spaceSm),
        Text(
          event.description,
          style: const TextStyle(
            fontSize: AppValues.fontBody,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget buildTicketPriceCard(EventModel event, double ticketPrice) {
    return Container(
      padding: const EdgeInsets.all(AppValues.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.infoBg.withOpacity(0.3),
        borderRadius: BorderRadius.circular(AppValues.radiusLg),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TICKET PRICE",
                    style: TextStyle(
                      fontSize: AppValues.fontCaption,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        ticketPrice == 0
                            ? 'Free'
                            : '\$${ticketPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      if (ticketPrice != 0)
                        const Text(
                          "/ea",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                ],
              ),
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppValues.radiusFull),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18),
                      color: AppColors.textSecondary,
                      onPressed: () {
                        if (_ticketQuantity > 1) {
                          setState(() => _ticketQuantity--);
                        }
                      },
                    ),
                    SizedBox(
                      width: 24,
                      child: Text(
                        "$_ticketQuantity",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: AppValues.fontBodyLg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.add, size: 18),
                        color: AppColors.white,
                        onPressed: () {
                          if (event.remainingQuota > _ticketQuantity) {
                            setState(() => _ticketQuantity++);
                          } else {
                            _showError(
                              'Sisa tiket hanya ${event.remainingQuota}',
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppValues.spaceLg),
          Divider(color: AppColors.primary.withOpacity(0.1), height: 1),
          const SizedBox(height: AppValues.spaceLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total (inc. taxes)",
                style: TextStyle(color: AppColors.textSecondary),
              ),
              Text(
                '\$${(ticketPrice * _ticketQuantity).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildBottomBar(EventModel event, double ticketPrice) {
    return Container(
      padding: const EdgeInsets.all(AppValues.spaceLg),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppValues.elevationLg,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ButtonPrimary(
          text: event.isSoldOut ? "Sold Out" : "Buy ticket",
          icon: event.isSoldOut ? Icons.block : Icons.shopping_cart_outlined,
          backgroundColor:
              event.isSoldOut ? AppColors.textMuted : AppColors.primaryDark,
          isLoading: _isValidating,
          onPressed: event.isSoldOut ? null : () => _handleBuyTicket(event),
        ),
      ),
    );
  }
}
