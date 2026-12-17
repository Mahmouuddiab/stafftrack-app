import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/app_exception.dart';

abstract class LocationDs {
  Future<({double latitude, double longitude})> getCurrent();
}

class LocationDsImpl implements LocationDs {
  @override
  Future<({double latitude, double longitude})> getCurrent() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw ServerException('Please turn on location on your phone');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw ServerException(
          'Location permission is required to record attendance',
        );
      }
      if (permission == LocationPermission.deniedForever) {
        throw ServerException('Enable location for StaffTrack in Settings');
      }

      if (await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced) {
        throw ServerException('Please allow precise location for StaffTrack');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      if (position.isMocked && !kDebugMode) {
        throw ServerException('Fake location detected');
      }

      return (latitude: position.latitude, longitude: position.longitude);
    } on ServerException {
      rethrow;
    } on TimeoutException {
      throw ServerException('Could not get your location, please try again');
    } catch (e, st) {
      debugPrint('getCurrent location error: $e\n$st');
      throw ServerException('Could not get your location');
    }
  }
}