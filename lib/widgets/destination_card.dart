import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/destination.dart';
import '../providers/destination_provider.dart';
import '../screens/destination_detail_screen.dart';
import 'destination_image.dart';

/// Card shown in the destination list and favourites list.
class DestinationCard extends StatelessWidget {
  final Destination destination;
  const DestinationCard({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    final d = destination;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
            context, DestinationDetailScreen.routeName,
            arguments: d),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                DestinationImage(url: d.imageUrl, height: 160),
                Positioned(
                  right: 4,
                  top: 4,
                  child: IconButton.filledTonal(
                    tooltip:
                        d.isFavourite ? 'Remove from favourites' : 'Add to favourites',
                    icon: Icon(d.isFavourite ? Icons.favorite : Icons.favorite_border,
                        color: d.isFavourite ? Colors.red : null),
                    onPressed: () =>
                        context.read<DestinationProvider>().toggleFavourite(d),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.name, style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 16),
                      const SizedBox(width: 4),
                      Expanded(child: Text('${d.location} • ${d.category}')),
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      Text(' ${d.rating}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('~\$${d.pricePerDay.toStringAsFixed(0)} / day',
                      style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
