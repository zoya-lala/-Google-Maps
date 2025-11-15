import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class DirectionsService {
  final String apiKey = "AIzaSyCxfTLxrB2SxqrkxdCeWwErvOcXHrGSsF0";

  Future<Map<String, dynamic>?> getRoute(LatLng start, LatLng end) async {
    final url = Uri.parse(
      "https://maps.googleapis.com/maps/api/directions/json"
      "?origin=${start.latitude},${start.longitude}"
      "&destination=${end.latitude},${end.longitude}"
      "&key=$apiKey",
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      return null;
    }

    final data = jsonDecode(response.body);

    if (data["status"] != "OK") {
      return null;
    }

    final route = data["routes"][0];
    final leg = route["legs"][0];

    List<LatLng> polylinePoints = _decodePolyline(
      route["overview_polyline"]["points"],
    );

    return {
      "polyline": polylinePoints,
      "distance": leg["distance"]["text"],
      "duration": leg["duration"]["text"],
      "bounds": LatLngBounds(
        southwest: LatLng(
          route["bounds"]["southwest"]["lat"],
          route["bounds"]["southwest"]["lng"],
        ),
        northeast: LatLng(
          route["bounds"]["northeast"]["lat"],
          route["bounds"]["northeast"]["lng"],
        ),
      ),
    };
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> polyline = [];

    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }

    return polyline;
  }
}
