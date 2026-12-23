import 'package:geolocator/geolocator.dart';

class DeviceCoordinates {
  final double latitude;
  final double longitude;
  const DeviceCoordinates(this.latitude, this.longitude);
}

Future<DeviceCoordinates> fetchCurrentCoordinates() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Location services are disabled. Please enable GPS.');
  }

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw Exception('Location permission denied. Select a city preset or enable GPS in Settings.');
  }

  final last = await Geolocator.getLastKnownPosition();
  if (last != null) {
    return DeviceCoordinates(last.latitude, last.longitude);
  }

  final current = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.medium,
      timeLimit: Duration(seconds: 12),
    ),
  );
  return DeviceCoordinates(current.latitude, current.longitude);
}
