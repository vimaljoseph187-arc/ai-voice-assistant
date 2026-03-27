import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static StreamSubscription<Position>? _positionStream;
  static Position? _lastKnownPosition;
  static Placemark? _lastKnownPlacemark;

  static Future<bool> isLocationEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  static Future<bool> isLocationDisabled() async {
    return !await Geolocator.isLocationServiceEnabled();
  }

  static Future<bool> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    return permission == LocationPermission.whileInUse ||
           permission == LocationPermission.always;
  }

  static Future<Position> getCurrentLocation() async {
    try {
      _lastKnownPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return _lastKnownPosition!;
    } catch (e) {
      print('❌ Error getting location: $e');
      rethrow;
    }
  }

  static Future<Placemark> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        _lastKnownPlacemark = placemarks.first;
        return placemarks.first;
      }
      throw Exception('No address found');
    } catch (e) {
      print('❌ Error getting address: $e');
      rethrow;
    }
  }

  static Future<List<Location>> getCoordinatesFromAddress(String address) async {
    try {
      return await locationFromAddress(address);
    } catch (e) {
      print('❌ Error getting coordinates: $e');
      return [];
    }
  }

  static Stream<Position> getLocationStream({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilter = 10,
  }) {
    _positionStream?.cancel();
    _positionStream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      ),
    ).listen((position) {
      _lastKnownPosition = position;
    });

    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      ),
    );
  }

  static void stopLocationUpdates() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  static double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  static Future<double> getDistanceToPlace(String address) async {
    try {
      final locations = await getCoordinatesFromAddress(address);
      if (locations.isNotEmpty) {
        final currentPos = await getCurrentLocation();
        return calculateDistance(
          currentPos.latitude,
          currentPos.longitude,
          locations.first.latitude,
          locations.first.longitude,
        );
      }
      return -1;
    } catch (e) {
      print('❌ Error calculating distance: $e');
      return -1;
    }
  }

  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    } else {
      final km = meters / 1000;
      return '${km.toStringAsFixed(1)} km';
    }
  }

  static Position? get lastKnownPosition => _lastKnownPosition;
  static Placemark? get lastKnownPlacemark => _lastKnownPlacemark;

  static void dispose() {
    stopLocationUpdates();
  }
}