import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/order_model.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';
import 'package:viet_du_ky/providers/booking_controller.dart';
import 'package:viet_du_ky/utils/app_colors.dart';
import 'package:viet_du_ky/utils/app_constants.dart';
import 'package:viet_du_ky/utils/app_routes.dart';
import 'package:viet_du_ky/widgets/common/app_network_image.dart';

class ReviewToursView extends StatefulWidget {
  const ReviewToursView({super.key});

  @override
  State<ReviewToursView> createState() => _ReviewToursViewState();
}

class _ReviewToursViewState extends State<ReviewToursView> {
  Set<int> _reviewedDestinationIds = {};
  bool _isLoadingReviewedDestinations = true;

  @override
  void initState() {
    super.initState();
    BookingController.instance.addListener(_onOrdersChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BookingController.instance.loadMyOrders();
      _loadReviewedDestinations();
    });
  }

  @override
  void dispose() {
    BookingController.instance.removeListener(_onOrdersChanged);
    super.dispose();
  }

  void _onOrdersChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _openReview(OrderModel order) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.writeReview,
      arguments: order.destinationId,
    );
    if (mounted) await _loadReviewedDestinations();
  }

  Future<void> _loadReviewedDestinations() async {
    final userId = AuthController.instance.currentUser?.userId;
    if (userId == null) {
      if (mounted) {
        setState(() {
          _reviewedDestinationIds = {};
          _isLoadingReviewedDestinations = false;
        });
      }
      return;
    }

    setState(() => _isLoadingReviewedDestinations = true);
    final reviewedDestinationIds =
        await DatabaseHelper.instance.getReviewedDestinationIdsForUser(userId);
    if (!mounted) return;
    setState(() {
      _reviewedDestinationIds = reviewedDestinationIds;
      _isLoadingReviewedDestinations = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingController = BookingController.instance;
    final userId = AuthController.instance.currentUser?.userId;
    final bookedTours = bookingController.myOrders
        .where(
          (order) => order.userId == userId && order.status != 'CANCELLED',
        )
        .toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppConstants.margin,
                MediaQuery.of(context).padding.top + 76,
                AppConstants.margin,
                MediaQuery.of(context).padding.bottom + 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Chọn tour bạn đã đặt để viết cảm nhận và đánh giá hành trình.',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_isLoadingReviewedDestinations ||
                      (bookingController.isLoadingOrders &&
                          bookedTours.isEmpty))
                    const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (bookedTours.isEmpty)
                    _buildEmptyState()
                  else
                    ...bookedTours.map(_buildTourCard),
                ],
              ),
            ),
          ),
          _buildHeader(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: topPadding + 64,
            padding: EdgeInsets.only(
              top: topPadding,
              left: AppConstants.margin,
              right: AppConstants.margin,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface.withOpacity(0.9),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Chọn tour để đánh giá',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTourCard(OrderModel order) {
    final hasReviewed = _reviewedDestinationIds.contains(order.destinationId);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              AppNetworkImage(
                imageUrl: order.destinationImage ?? AppConstants.hueHistoryUrl,
                width: 82,
                height: 82,
                borderRadius: BorderRadius.circular(14),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.destinationName ?? 'Tour du lịch',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Mã đơn: ${order.orderCode}',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Ngày đặt: ${order.bookingDate}',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _statusLabel(order.status),
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasReviewed)
            Container(
              width: double.infinity,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: AppColors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Đã đánh giá',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: () => _openReview(order),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryContainer,
                  foregroundColor: AppColors.onSecondaryContainer,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: const Icon(Icons.star_outline_rounded, size: 18),
                label: Text(
                  'Viết đánh giá cho tour này',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'COMPLETED':
        return 'Đã hoàn thành';
      case 'PAID':
        return 'Đã thanh toán';
      case 'PENDING':
        return 'Đang chờ xác nhận';
      default:
        return status;
    }
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.luggage_outlined,
            size: 44,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 12),
          Text(
            'Bạn chưa có tour đã đặt',
            style: GoogleFonts.beVietnamPro(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Các tour đã đặt sẽ xuất hiện tại đây để bạn chọn viết đánh giá.',
            textAlign: TextAlign.center,
            style: GoogleFonts.beVietnamPro(
              fontSize: 12,
              height: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
