import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../providers/report_provider.dart';
import '../reports/report_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Set<Marker> _markers = {};
  final LatLng _initialPosition = const LatLng(36.7538, 3.0588); // Algiers default

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMarkers());
  }

  void _loadMarkers() {
    final reports = context.read<ReportProvider>().reports;
    setState(() {
      _markers.clear();
      for (final report in reports) {
        final icon = _getMarkerIcon(report.status);
        _markers.add(
          Marker(
            markerId: MarkerId(report.id),
            position: LatLng(report.latitude, report.longitude),
            icon: icon,
            infoWindow: InfoWindow(
              title: report.title,
              snippet: report.statusLabel,
              onTap: () => _openReport(report.id),
            ),
          ),
        );
      }
    });
  }

  BitmapDescriptor _getMarkerIcon(String status) {
    switch (status) {
      case 'resolved':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case 'in_progress':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
      default:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);
    }
  }

  void _openReport(String id) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReportDetailScreen(reportId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carte des signalements')),
      body: Consumer<ReportProvider>(
        builder: (_, provider, __) {
          if (provider.reports.isEmpty) {
            return const Center(child: Text('Aucun signalement sur la carte'));
          }
          return GoogleMap(
            initialCameraPosition: CameraPosition(target: _initialPosition, zoom: 12),
            markers: _markers,
            onMapCreated: (ctrl) {},
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            mapType: MapType.normal,
          );
        },
      ),
    );
  }
}
