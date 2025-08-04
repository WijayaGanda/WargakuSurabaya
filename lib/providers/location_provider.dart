import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import '../services/places_service.dart';
import '../services/api_service.dart';
import '../models/wilayah_strategis_model.dart';

class LocationProvider with ChangeNotifier {
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  LatLng? _selectedPosition; // For search results
  String? _currentAddress;
  String? _selectedAddress; // For search results
  bool _isLoading = false;
  String? _errorMessage;
  final Set<Marker> _markers = {};
  MapType _mapType = MapType.normal;
  List<String> _searchSuggestions = [];
  List<PlacePrediction> _placePredictions = [];
  List<WilayahStrategisModel> _wilayahStrategis = [];
  Timer? _debounceTimer;

  // Getters
  GoogleMapController? get mapController => _mapController;
  LatLng? get currentPosition => _currentPosition;
  LatLng? get selectedPosition => _selectedPosition;
  String? get currentAddress => _currentAddress;
  String? get selectedAddress => _selectedAddress;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Set<Marker> get markers => _markers;
  MapType get mapType => _mapType;
  List<String> get searchSuggestions => _searchSuggestions;
  List<PlacePrediction> get placePredictions => _placePredictions;
  List<WilayahStrategisModel> get wilayahStrategis => _wilayahStrategis;

  // Default location (Surabaya City Center)
  static const LatLng defaultLocation = LatLng(-7.2575, 112.7521);

  // Constructor
  LocationProvider() {
    _loadWilayahStrategis();
  }

  // Load wilayah strategis from API
  Future<void> _loadWilayahStrategis() async {
    try {
      final apiService = ApiService();
      _wilayahStrategis = await apiService.getWilayahStrategis();
      debugPrint('Loaded ${_wilayahStrategis.length} wilayah strategis');
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading wilayah strategis: $e');
      // Keep empty list on error
    }
  }

  // Public method to reload wilayah strategis
  Future<void> reloadWilayahStrategis() async {
    await _loadWilayahStrategis();
  }

  // Force refresh wilayah strategis from API
  Future<void> refreshWilayahStrategis() async {
    try {
      debugPrint('Force refreshing wilayah strategis...');
      final apiService = ApiService();
      final newData = await apiService.getWilayahStrategis();

      // Update only if data is different
      if (newData.length != _wilayahStrategis.length ||
          !_areWilayahStrategisEqual(newData, _wilayahStrategis)) {
        _wilayahStrategis = newData;
        debugPrint(
            'Wilayah strategis updated: ${_wilayahStrategis.length} items');
        notifyListeners();
      } else {
        debugPrint('Wilayah strategis unchanged');
      }
    } catch (e) {
      debugPrint('Error refreshing wilayah strategis: $e');
    }
  }

  // Helper method to compare wilayah strategis lists
  bool _areWilayahStrategisEqual(
      List<WilayahStrategisModel> list1, List<WilayahStrategisModel> list2) {
    if (list1.length != list2.length) return false;

    for (int i = 0; i < list1.length; i++) {
      if (list1[i].id != list2[i].id ||
          list1[i].nama != list2[i].nama ||
          list1[i].latitude != list2[i].latitude ||
          list1[i].longitude != list2[i].longitude) {
        return false;
      }
    }
    return true;
  }

  // Initialize map controller
  void onMapCreated(GoogleMapController controller) {
    try {
      _mapController = controller;
      notifyListeners();
      debugPrint('Map controller initialized successfully');
    } catch (e) {
      debugPrint('Error initializing map controller: $e');
      _setError('Gagal menginisialisasi peta');
    }
  }

  // Get current location
  Future<void> getCurrentLocation() async {
    if (_isLoading) return; // Prevent multiple calls

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setError('Layanan lokasi tidak aktif. Aktifkan GPS terlebih dahulu.');
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _setError(
              'Izin lokasi ditolak. Berikan izin untuk mengakses lokasi.');
          _isLoading = false;
          notifyListeners();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _setError(
            'Izin lokasi ditolak secara permanen. Aktifkan di pengaturan aplikasi.');
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      _currentPosition = LatLng(position.latitude, position.longitude);

      // Set selected position to current location untuk update textfield
      _selectedPosition = _currentPosition;

      // Get address from coordinates
      await _getAddressFromCoordinates(_currentPosition!);

      // Set selected address to current address untuk update textfield
      _selectedAddress = _currentAddress;

      // Clear existing markers before adding new one
      _markers.clear();

      // Add marker for current location
      _addMarker(_currentPosition!, 'Lokasi Saat Ini',
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue));

      // Move camera to current location
      final controller = _mapController;
      if (controller != null && _currentPosition != null) {
        try {
          await controller.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: _currentPosition!,
                zoom: 15.0,
              ),
            ),
          );
        } catch (e) {
          debugPrint('Error animating to current location: $e');
          // Don't set error message here as location was still found
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error getting location: $e');
      _setError('Gagal mendapatkan lokasi: ${e.toString()}');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get address from coordinates
  Future<void> _getAddressFromCoordinates(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;

        // Build comprehensive address
        String address = '';

        // Add name (business name, landmark, etc.)
        if (placemark.name != null &&
            placemark.name!.isNotEmpty &&
            placemark.name != placemark.street) {
          address += '${placemark.name}, ';
        }

        // Add street
        if (placemark.street != null && placemark.street!.isNotEmpty) {
          address += '${placemark.street}, ';
        }

        // Add sub-locality (area/district)
        if (placemark.subLocality != null &&
            placemark.subLocality!.isNotEmpty) {
          address += '${placemark.subLocality}, ';
        }

        // Add locality (city)
        if (placemark.locality != null && placemark.locality!.isNotEmpty) {
          address += '${placemark.locality}, ';
        }

        // Add administrative area (province/state)
        if (placemark.administrativeArea != null &&
            placemark.administrativeArea!.isNotEmpty) {
          address += '${placemark.administrativeArea}, ';
        }

        // Add country
        if (placemark.country != null && placemark.country!.isNotEmpty) {
          address += placemark.country!;
        }

        // Clean up the address
        address =
            address.replaceAll(RegExp(r',\s*$'), ''); // Remove trailing comma
        address =
            address.replaceAll(RegExp(r',\s*,'), ','); // Remove double commas

        // If address is empty, use coordinates
        if (address.isEmpty) {
          address =
              'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
        }

        if (position == _currentPosition) {
          _currentAddress = address;
        } else if (position == _selectedPosition) {
          _selectedAddress = address;
        }

        debugPrint('Address found: $address');
        debugPrint(
            'Placemark details: name=${placemark.name}, street=${placemark.street}, subLocality=${placemark.subLocality}, locality=${placemark.locality}');
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
      // Fallback to coordinates
      final address =
          'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
      if (position == _currentPosition) {
        _currentAddress = address;
      } else if (position == _selectedPosition) {
        _selectedAddress = address;
      }
    }
  }

  // Add marker
  void _addMarker(LatLng position, String markerId, BitmapDescriptor icon) {
    String title = markerId;
    String snippet = '';

    if (position == _currentPosition) {
      title = 'Lokasi Saat Ini';
      snippet = _currentAddress ?? 'Alamat tidak tersedia';
    } else if (position == _selectedPosition) {
      title = 'Lokasi Dipilih';
      snippet = _selectedAddress ?? 'Alamat tidak tersedia';
    }

    // Extract place name from address if available
    if (snippet.isNotEmpty) {
      List<String> parts = snippet.split(', ');
      if (parts.isNotEmpty) {
        // Try to get place name from the first part
        String placeName = parts[0];
        if (placeName.isNotEmpty &&
            !placeName.startsWith('Jl') &&
            !placeName.startsWith('Jalan')) {
          title = placeName;
        }
      }
    }

    _markers.add(
      Marker(
        markerId: MarkerId(markerId),
        position: position,
        icon: icon,
        infoWindow: InfoWindow(
          title: title,
          snippet: snippet,
        ),
      ),
    );
    notifyListeners();
  }

  // Search location by address
  Future<void> searchLocation(String address) async {
    if (_isLoading) return; // Prevent multiple calls

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      List<Location> locations = [];

      // Try different search variations
      List<String> searchQueries = [
        address, // Original query
        '$address, Surabaya', // With city
        '$address, Surabaya, Jawa Timur', // With city and province
        '$address, Surabaya, Indonesia', // With city and country
      ];

      for (String query in searchQueries) {
        try {
          locations = await locationFromAddress(query);
          if (locations.isNotEmpty) {
            debugPrint('Found location with query: $query');
            break;
          }
        } catch (e) {
          debugPrint('Failed to find location with query: $query - $e');
          continue;
        }
      }

      if (locations.isNotEmpty) {
        final location = locations.first;
        final position = LatLng(location.latitude, location.longitude);

        // Set as selected position
        _selectedPosition = position;

        // Clear existing markers
        _markers.clear();

        // Get address for searched location first
        await _getAddressFromCoordinates(position);

        // Add marker for searched location
        _addMarker(position, 'Lokasi Dipilih',
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed));

        // Move camera to searched location
        final controller = _mapController;
        if (controller != null) {
          try {
            await controller.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(
                  target: position,
                  zoom: 16.0,
                ),
              ),
            );
          } catch (e) {
            debugPrint('Error animating to searched location: $e');
            // Don't set error message here as location was still found
          }
        }
      } else {
        _setError('Lokasi "$address" tidak ditemukan');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error searching location: $e');
      _setError('Gagal mencari lokasi: ${e.toString()}');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search location with debounce and suggestions
  Future<void> searchLocationWithSuggestions(String query) async {
    if (query.isEmpty) {
      _searchSuggestions.clear();
      notifyListeners();
      return;
    }

    // Reload wilayah strategis to ensure fresh data
    if (_wilayahStrategis.isEmpty) {
      await reloadWilayahStrategis();
    }

    // Cancel previous timer
    _debounceTimer?.cancel();

    // Start new timer for debounce
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _generateSearchSuggestions(query);
    });
  }

  // Public method to generate suggestions without changing location
  void generateSuggestionsOnly(String query) {
    _generateSearchSuggestions(query);
    // Hanya notify jika tidak sedang loading location lain
    if (!_isLoading) {
      notifyListeners();
    }
  }

  // Generate search suggestions
  void _generateSearchSuggestions(String query) {
    _searchSuggestions.clear();

    // Use wilayah strategis from API if available, otherwise use predefined suggestions
    List<String> suggestions = [];

    if (_wilayahStrategis.isNotEmpty) {
      // Add strategic locations from API
      for (var wilayah in _wilayahStrategis) {
        suggestions.add(wilayah.nama);
      }
    } else {
      // Fallback predefined suggestions for Surabaya
      suggestions = [
        'Balai Kota Surabaya',
        'Tugu Pahlawan Surabaya',
        'Jembatan Suramadu',
        'Masjid Al Akbar Surabaya',
        'Kebun Binatang Surabaya',
        'Monumen Kapal Selam',
        'Stasiun Gubeng',
        'Stasiun Pasar Turi',
        'Terminal Purabaya',
        'Bandara Juanda',
        'Universitas Airlangga',
        'ITS Surabaya',
        'Petra University',
        'Taman Bungkul',
        'Pakuwon Mall',
        'Galaxy Mall',
        'Ciputra World Mall',
        'Lenmarc Mall',
        'Royal Plaza',
        'Kota Kasablanka',
        'Rumah Sakit Dr. Soetomo',
        'Pasar Genteng',
        'Pasar Atom',
        'Kawasan Industri SIER',
        'Pelabuhan Tanjung Perak',
        'Jalan Tunjungan',
        'Jalan Raya Darmo',
        'Jalan Ahmad Yani',
        'Jalan Basuki Rahmat',
        'Kelurahan Gubeng',
        'Kelurahan Tegalsari',
        'Kelurahan Wonokromo',
        'Surabaya Town Square',
        'Masjid Ampel',
        'Kampung Arab',
        'Chinatown Surabaya',
        'Hotel Majapahit',
        'Graha Pena',
        'Wisma BII',
        'Gedung Grahadi',
      ];
    }

    // Filter suggestions based on query
    String queryLower = query.toLowerCase();
    for (String suggestion in suggestions) {
      if (suggestion.toLowerCase().contains(queryLower)) {
        _searchSuggestions.add(suggestion);
      }
    }

    // Limit to 10 suggestions
    if (_searchSuggestions.length > 10) {
      _searchSuggestions = _searchSuggestions.take(10).toList();
    }

    notifyListeners();
  }

  // Clear search suggestions
  void clearSearchSuggestions() {
    _searchSuggestions.clear();
    _placePredictions.clear();
    notifyListeners();
  }

  // Get Places API predictions
  Future<void> getPlacePredictions(String query) async {
    if (query.isEmpty) {
      _placePredictions.clear();
      notifyListeners();
      return;
    }

    try {
      _placePredictions = await PlacesService.getPlacePredictions(query);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching place predictions: $e');
      _placePredictions.clear();
      notifyListeners();
    }
  }

  // Search location by place ID
  Future<void> searchLocationByPlaceId(String placeId) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      PlaceDetails? placeDetails = await PlacesService.getPlaceDetails(placeId);

      if (placeDetails != null) {
        final position = LatLng(placeDetails.latitude, placeDetails.longitude);

        // Set as selected position
        _selectedPosition = position;
        _selectedAddress = placeDetails.formattedAddress;

        // Clear existing markers
        _markers.clear();

        // Add marker for searched location
        _addMarker(position, 'Lokasi Dipilih',
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed));

        // Move camera to searched location
        final controller = _mapController;
        if (controller != null) {
          try {
            await controller.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(
                  target: position,
                  zoom: 16.0,
                ),
              ),
            );
          } catch (e) {
            debugPrint('Error animating to place: $e');
          }
        }

        // Clear predictions
        _placePredictions.clear();
      } else {
        _setError('Tidak dapat menemukan detail lokasi');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error searching location by place ID: $e');
      _setError('Gagal mencari lokasi');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Select wilayah strategis
  Future<void> selectWilayahStrategis(String namaWilayah) async {
    if (_isLoading) return;

    // Find wilayah strategis by name
    WilayahStrategisModel? selectedWilayah;
    for (var wilayah in _wilayahStrategis) {
      if (wilayah.nama == namaWilayah) {
        selectedWilayah = wilayah;
        break;
      }
    }

    if (selectedWilayah == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final position =
          LatLng(selectedWilayah.latitude, selectedWilayah.longitude);

      // Set as selected position
      _selectedPosition = position;
      _selectedAddress = '${selectedWilayah.nama}, ${selectedWilayah.alamat}';

      // Clear existing markers
      _markers.clear();

      // Add marker for selected wilayah strategis
      _addMarker(position, 'Wilayah Strategis',
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen));

      // Move camera to selected location
      final controller = _mapController;
      if (controller != null) {
        try {
          await controller.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: position,
                zoom: 16.0,
              ),
            ),
          );
        } catch (e) {
          debugPrint('Error animating to wilayah strategis: $e');
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error selecting wilayah strategis: $e');
      _setError('Gagal memilih lokasi strategis');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Set error message with debounce to prevent spam
  void _setError(String message) {
    if (_errorMessage != message) {
      _errorMessage = message;
      notifyListeners();
    }
  }

  // Zoom in
  void zoomIn() {
    final controller = _mapController;
    if (controller != null) {
      try {
        controller.animateCamera(CameraUpdate.zoomIn());
      } catch (e) {
        debugPrint('Error zooming in: $e');
        _setError('Tidak dapat mengatur zoom');
      }
    }
  }

  // Zoom out
  void zoomOut() {
    final controller = _mapController;
    if (controller != null) {
      try {
        controller.animateCamera(CameraUpdate.zoomOut());
      } catch (e) {
        debugPrint('Error zooming out: $e');
        _setError('Tidak dapat mengatur zoom');
      }
    }
  }

  // Change map type
  void changeMapType(MapType mapType) {
    _mapType = mapType;
    notifyListeners();
  }

  // Get selected location info (from search results or current location)
  Map<String, dynamic>? getSelectedLocationInfo() {
    if (_selectedPosition != null) {
      return {
        'latitude': _selectedPosition!.latitude,
        'longitude': _selectedPosition!.longitude,
        'address': _selectedAddress ?? 'Alamat tidak tersedia',
      };
    } else if (_currentPosition != null) {
      return {
        'latitude': _currentPosition!.latitude,
        'longitude': _currentPosition!.longitude,
        'address': _currentAddress ?? 'Alamat tidak tersedia',
      };
    }
    return null;
  }

  // Select current location as final selection
  void selectCurrentLocation() {
    if (_currentPosition != null) {
      _selectedPosition = _currentPosition;
      _selectedAddress = _currentAddress;

      // Clear existing markers and add selected marker
      _markers.clear();
      _addMarker(_selectedPosition!, 'Lokasi Dipilih',
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed));

      notifyListeners();
    }
  }

  // Reset selection and return to initial map state
  void resetSelection() {
    _selectedPosition = null;
    _selectedAddress = null;
    _markers.clear();

    // Reset to initial state - no current location, back to default location
    _currentPosition = null;
    _currentAddress = null;

    // Move camera back to default location (Surabaya City Center)
    if (_mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          const CameraPosition(
            target: defaultLocation,
            zoom: 12.0,
          ),
        ),
      );
    }

    notifyListeners();
  }

  // Clear all data
  void clearAll() {
    _currentPosition = null;
    _selectedPosition = null;
    _currentAddress = null;
    _selectedAddress = null;
    _markers.clear();
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }
}
