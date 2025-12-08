import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedReservationDateProvider = StateProvider.autoDispose<DateTime>(
  (ref) => DateTime.now(),
);
