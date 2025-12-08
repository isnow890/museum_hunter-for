import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../places/models/places.dart';
import '../../../../home/screens/widgets/reservation_card.dart';

class MuseumListItem extends ConsumerWidget {
  const MuseumListItem({
    super.key,
    required this.place,
    required this.index,
  });

  final FetchPlacesResponse place;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.small),
      child: ReservationCard(model: place),
    );
  }
}
