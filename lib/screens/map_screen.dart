import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../services/directions_service.dart';
import '../services/location_service.dart';
import '../widgets/map_input_panel.dart';

class MapScreen extends StatefulWidget {
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;

  LatLng? _currentLocation;
  LatLng? startPoint;
  LatLng? endPoint;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  String? distance;
  String? duration;

  final DirectionsService directionsService = DirectionsService();

  @override
  void initState() {
    super.initState();
    _loadCurrentLocation();
  }

  Future<void> _loadCurrentLocation() async {
    final pos = await LocationService.getCurrentLocation();
    if (pos != null) {
      setState(() => _currentLocation = LatLng(pos.latitude, pos.longitude));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Location permission denied or unable to fetch location.",
          ),
        ),
      );
    }
  }

  Future<void> _drawRoute() async {
    if (startPoint == null || endPoint == null) return;

    final result = await directionsService.getRoute(startPoint!, endPoint!);
    if (result == null) return;

    final polyline = result["polyline"] as List<LatLng>;

    setState(() {
      distance = result["distance"];
      duration = result["duration"];
      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: const PolylineId("route"),
          points: polyline,
          width: 5,
          color: Colors.blue,
        ),
      );

      _markers
        ..clear()
        ..add(
          Marker(
            markerId: const MarkerId('start'),
            position: startPoint!,
            infoWindow: const InfoWindow(title: 'Start'),
            draggable: true,
            onDragEnd: (newPos) => setState(() => startPoint = newPos),
          ),
        )
        ..add(
          Marker(
            markerId: const MarkerId('end'),
            position: endPoint!,
            infoWindow: const InfoWindow(title: 'End'),
            draggable: true,
            onDragEnd: (newPos) => setState(() => endPoint = newPos),
          ),
        );
    });

    final bounds = result["bounds"] as LatLngBounds;
    mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Flutter Google Maps")),
      body: Stack(
        children: [
          GoogleMap(
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) => mapController = controller,
            initialCameraPosition: CameraPosition(
              target: _currentLocation ?? const LatLng(20.5937, 78.9629),
              zoom: 5,
            ),
            markers: _markers,
            polylines: _polylines,
            onTap: (LatLng tappedPoint) {
              setState(() {
                if (startPoint == null) {
                  startPoint = tappedPoint;
                  _markers.add(
                    Marker(
                      markerId: const MarkerId('start'),
                      position: tappedPoint,
                      infoWindow: const InfoWindow(title: 'Start'),
                      draggable: true,
                      onDragEnd: (newPos) {
                        setState(() {
                          startPoint = newPos;

                          if (endPoint != null) _drawRoute();
                        });
                      },
                    ),
                  );
                } else if (endPoint == null) {
                  endPoint = tappedPoint;
                  _markers.add(
                    Marker(
                      markerId: const MarkerId('end'),
                      position: tappedPoint,
                      infoWindow: const InfoWindow(title: 'End'),
                      draggable: true,
                      onDragEnd: (newPos) {
                        setState(() {
                          endPoint = newPos;

                          if (startPoint != null) _drawRoute();
                        });
                      },
                    ),
                  );

                  _drawRoute();
                }
              });
            },
          ),

          Align(
            alignment: Alignment.topCenter,
            child: MapInputPanel(
              onStartSelected: (loc) => setState(() => startPoint = loc),
              onEndSelected: (loc) => setState(() => endPoint = loc),
              onRouteRequested: _drawRoute,
            ),
          ),

          if (distance != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Distance: $distance  |  Duration: $duration",
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
