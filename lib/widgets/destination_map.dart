import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/destination.dart';

/// OpenStreetMap tile layer shared by every map in the app.
/// Map tiles are downloaded, so maps need an internet connection.
TileLayer buildTileLayer() => TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      // Identifies the app to the tile server (see the OSM tile usage policy).
      userAgentPackageName: 'com.example.abc_travels',
    );

/// Attribution required by OpenStreetMap's licence (shown as a small
/// info icon that expands when tapped).
Widget buildAttribution() => RichAttributionWidget(
  showFlutterMapAttribution: false,
  attributions: [
    TextSourceAttribution('OpenStreetMap contributors'),
  ],
);


/// Small, non-interactive map showing one destination (used on the detail
/// screen, so it does not fight with page scrolling).
class DestinationMiniMap extends StatelessWidget {
  final Destination destination;
  const DestinationMiniMap({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    final point = LatLng(destination.latitude!, destination.longitude!);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 200,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: 11,
            interactionOptions:
                const InteractionOptions(flags: InteractiveFlag.none),
          ),
          children: [
            buildTileLayer(),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: Icon(Icons.location_on,
                      size: 44, color: Theme.of(context).colorScheme.error),
                ),
              ],
            ),
            buildAttribution(),
          ],
        ),
      ),
    );
  }
}
