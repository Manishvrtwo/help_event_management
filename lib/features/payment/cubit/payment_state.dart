abstract class PaymentState {}

class PaymentInitial extends PaymentState {}

class PaymentProcessing extends PaymentState {}

class PaymentSuccess extends PaymentState {
  final String bookingId;
  final String qrCodeData;
  PaymentSuccess(this.bookingId, this.qrCodeData);
}

class PaymentFailed extends PaymentState {
  final String message;
  PaymentFailed(this.message);
}
