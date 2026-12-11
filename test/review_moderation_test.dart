import 'package:flutter_test/flutter_test.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/order_model.dart';
import 'package:viet_du_ky/models/payment_model.dart';
import 'package:viet_du_ky/models/review_model.dart';
import 'package:viet_du_ky/utils/constants.dart';

void main() {
  test('review lifecycle, one per completed trip, private reason and reward', () async {
    // Run with --dart-define=USE_LOCAL_DEMO_DATA=true (no HTTP server).
    expect(AppConfig.useLocalDemoData, isTrue);
    final db = DatabaseHelper.instance;
    const userId = 2;
    const adminId = 1;
    const destinationId = 1;
    const orderId = 1;

    ReviewModel makeReview({int? trip = orderId, int user = userId,
        int destination = destinationId}) => ReviewModel(
      destinationId: destination,
      userId: user,
      orderId: trip,
      rating: 2,
      comment: 'Chuyến đi có một số điểm cần cải thiện.',
      createdAt: '2026-12-01T12:00:00',
      updatedAt: '2026-12-01T12:00:00',
    );
    final initialPoints = (await db.getUserById(userId))!.rewardPoints;
    final initialCount = (await db.getReviewsForDestination(destinationId)).length;

    // Reject uncompleted trips, missing IDs, mismatched destinations/users.
    await expectLater(db.submitReviewTransaction(makeReview()), throwsStateError);
    await expectLater(db.submitReviewTransaction(makeReview(trip: null)), throwsStateError);
    await db.updateOrderStatusByAdmin(orderId: orderId, newStatus: 'COMPLETED');
    await expectLater(db.submitReviewTransaction(makeReview(destination: 2)), throwsStateError);
    await expectLater(db.submitReviewTransaction(makeReview(user: adminId)), throwsStateError);

    await db.submitReviewTransaction(makeReview());
    Future<ReviewModel> ownReview() async =>
        (await db.getReviewsForUser(userId)).singleWhere((r) => r.orderId == orderId);
    final pending = await ownReview();
    final id = pending.reviewId!;
    expect(pending.status, 'PENDING');
    expect((await db.getReviewsForDestination(destinationId)).length, initialCount);
    expect((await db.getDestinationById(destinationId))!.reviewCount, initialCount);
    expect((await db.getUserById(userId))!.rewardPoints, initialPoints);
    await expectLater(db.submitReviewTransaction(makeReview()), throwsStateError);
    await expectLater(db.updateReviewStatus(id, 'VISIBLE', adminId: userId), throwsStateError);
    await expectLater(db.updateReviewStatus(id, 'HIDDEN', adminId: adminId, reason: '  '), throwsStateError);
    expect((await ownReview()).status, 'PENDING');

    const reason = 'Ngôn từ không phù hợp';
    await db.updateReviewStatus(id, 'HIDDEN', adminId: adminId, reason: reason);
    expect((await ownReview()).moderationNote, reason);
    expect((await ownReview()).status, 'HIDDEN');
    expect((await db.getReviewsForDestination(destinationId)).length, initialCount);
    expect((await db.getUserById(userId))!.rewardPoints, initialPoints);
    final notes = await db.getNotificationsForUser(userId, categoryFilter: 'system');
    final note = notes.singleWhere((n) => n.relatedOrderId == orderId);
    expect(note.content, contains(reason));
    expect(note.isRead, 0);
    expect((await db.getNotificationsForUser(adminId)).any((n) => n.notificationId == note.notificationId), isFalse);
    await expectLater(db.markNotificationRead(note.notificationId!, userId: adminId), throwsStateError);
    await db.markNotificationRead(note.notificationId!, userId: userId);
    expect((await db.getNotificationsForUser(userId)).singleWhere(
        (n) => n.notificationId == note.notificationId).isRead, 1);
    await expectLater(db.submitReviewTransaction(makeReview()), throwsStateError);

    // Restore: once only reward, public review no longer contains private reason.
    await db.updateReviewStatus(id, 'VISIBLE', adminId: adminId);
    final visible = (await db.getReviewsForDestination(destinationId))
        .singleWhere((r) => r.reviewId == id);
    expect(visible.moderationNote, isNull);
    expect(visible.isRewarded, 1);
    expect((await db.getUserById(userId))!.rewardPoints, initialPoints + 100);
    expect((await db.getDestinationById(destinationId))!.reviewCount, initialCount + 1);
    final countBefore = (await db.getNotificationsForUser(userId)).length;
    await db.updateReviewStatus(id, 'VISIBLE', adminId: adminId);
    expect((await db.getNotificationsForUser(userId)).length, countBefore);
    await db.updateReviewStatus(id, 'HIDDEN', adminId: adminId, reason: reason);
    expect((await db.getDestinationById(destinationId))!.reviewCount, initialCount);
    await db.updateReviewStatus(id, 'VISIBLE', adminId: adminId);
    expect((await db.getUserById(userId))!.rewardPoints, initialPoints + 100);

    // A second completed booking at the same destination can be reviewed.
    final second = await db.createOrderTransaction(
      order: const OrderModel(
        userId: userId,
        destinationId: destinationId,
        totalAmount: 1000000,
        bookingDate: '01/12/2026',
        status: 'COMPLETED',
        createdAt: '2026-12-01',
        updatedAt: '2026-12-01',
        orderCode: '#SECOND-TRIP',
        contactName: 'Test traveler',
        contactPhone: '',
        contactEmail: 'test@example.test',
      ),
      details: [],
      payment: const PaymentModel(orderId: 0, paymentMethod: 'CASH', amount: 1000000),
    );
    await db.submitReviewTransaction(makeReview(trip: second.orderId));
    expect((await db.getReviewsForUser(userId))
        .singleWhere((r) => r.orderId == second.orderId).status, 'PENDING');
  });
}
