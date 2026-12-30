import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/destination_provider.dart';
import '../widgets/destination_image.dart';
import '../widgets/destination_map.dart';
import '../widgets/state_views.dart';
import 'trip_form_screen.dart';

/// Full details for one destination, with favourite toggle and "Plan a trip".
class DestinationDetailScreen extends StatelessWidget {
  static const routeName = '/destination';
  final int destinationId;
  const DestinationDetailScreen({super.key, required this.destinationId});

  @override
  Widget build(BuildContext context) {
    // Look up from the provider so the favourite icon stays in sync.
    final d = context.watch<DestinationProvider>().byId(destinationId);
    if (d == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.error_outline, message: 'Destination not found.'),
      );
    }
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(d.name),
        actions: [
          IconButton(
            tooltip: 'Toggle favourite',
            icon: Icon(d.isFavourite ? Icons.favorite : Icons.favorite_border,
                color: d.isFavourite ? Colors.red : null),
            onPressed: () => context.read<DestinationProvider>().toggleFavourite(d),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DestinationImage(url: d.imageUrl, height: 240),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.name, style: textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Chip(avatar: const Icon(Icons.place, size: 16), label: Text(d.location)),
                      Chip(label: Text(d.category)),
                      Chip(avatar: const Icon(Icons.star, size: 16, color: Colors.amber), label: Text('${d.rating}')),
                      Chip(label: Text('~\$${d.pricePerDay.toStringAsFixed(0)} / day')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('About', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(d.description),
                  if (d.hasCoordinates) ...[
                    const SizedBox(height: 24),
                    Text('Location', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    DestinationMiniMap(destination: d),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.add_location_alt),
                      label: const Text('Plan a trip here'),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        TripFormScreen.routeName,
                        arguments: TripFormArgs(destinationId: d.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
