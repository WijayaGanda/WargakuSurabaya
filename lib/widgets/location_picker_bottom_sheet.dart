import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../utils/app_theme.dart';

class LocationPickerBottomSheet extends StatefulWidget {
  final Function(String address, double latitude, double longitude)
      onLocationSelected;

  const LocationPickerBottomSheet({
    super.key,
    required this.onLocationSelected,
  });

  @override
  State<LocationPickerBottomSheet> createState() =>
      _LocationPickerBottomSheetState();
}

class _LocationPickerBottomSheetState extends State<LocationPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSuggestions = false;
  Timer? _debounceTimer;
  LocationProvider? _locationProvider;
  bool _isUserTyping = false; // Flag to prevent listener interference

  @override
  void initState() {
    super.initState();
    // Don't automatically get current location to prevent errors
    // User can manually tap the location button if needed

    // Refresh wilayah strategis data when picker is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _locationProvider = context.read<LocationProvider>();
      _locationProvider!.refreshWilayahStrategis();
      _locationProvider!.addListener(_onLocationProviderChanged);
    });
  }

  void _onLocationProviderChanged() {
    if (_locationProvider != null && !_isUserTyping) {
      // Update suggestions visibility
      setState(() {
        _showSuggestions = _searchController.text.isNotEmpty &&
            (_locationProvider!.placePredictions.isNotEmpty ||
                _locationProvider!.searchSuggestions.isNotEmpty);
      });

      // HANYA update textfield untuk lokasi terpilih dan jika user tidak sedang mengetik
      if (!_searchFocusNode.hasFocus &&
          _locationProvider!.selectedPosition != null &&
          _locationProvider!.selectedAddress != null) {
        if (_searchController.text != _locationProvider!.selectedAddress!) {
          _searchController.text = _locationProvider!.selectedAddress!;
        }
      }
    }
  }

  @override
  void dispose() {
    _locationProvider?.removeListener(_onLocationProviderChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppTheme.primaryRed,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Pilih Lokasi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                  ),
                  // Close button
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: AppTheme.grey,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      decoration: InputDecoration(
                        hintText: 'Cari alamat di Surabaya...',
                        prefixIcon:
                            const Icon(Icons.search, color: AppTheme.grey),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Consumer<LocationProvider>(
                              builder: (context, locationProvider, child) {
                                final hasText =
                                    _searchController.text.isNotEmpty;
                                final hasSelection =
                                    locationProvider.selectedPosition != null;

                                // Show clear button if there's text OR if there's a selection
                                if (hasText || hasSelection) {
                                  return IconButton(
                                    onPressed: () {
                                      // Clear search suggestions dan reset lokasi dulu
                                      context
                                          .read<LocationProvider>()
                                          .clearSearchSuggestions();
                                      context
                                          .read<LocationProvider>()
                                          .resetSelection();

                                      // Kemudian clear textfield dan hide suggestions
                                      setState(() {
                                        _searchController.clear();
                                        _showSuggestions = false;
                                      });
                                    },
                                    icon: const Icon(Icons.clear,
                                        color: AppTheme.grey),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                            IconButton(
                              onPressed: () {
                                if (_searchController.text.isNotEmpty) {
                                  context
                                      .read<LocationProvider>()
                                      .searchLocation(_searchController.text);
                                  _searchFocusNode.unfocus();
                                  setState(() {
                                    _showSuggestions = false;
                                  });
                                }
                              },
                              icon: const Icon(Icons.search,
                                  color: AppTheme.primaryRed),
                            ),
                          ],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppTheme.primaryRed),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                      onChanged: (value) {
                        // Set flag bahwa user sedang mengetik
                        _isUserTyping = true;

                        // Show/hide suggestions immediately
                        setState(() {
                          _showSuggestions = value.isNotEmpty;
                        });

                        // Cancel previous timer
                        _debounceTimer?.cancel();

                        if (value.isNotEmpty) {
                          // Set new timer with 500ms delay untuk API calls
                          _debounceTimer =
                              Timer(const Duration(milliseconds: 500), () {
                            // Get place predictions from Google API
                            context
                                .read<LocationProvider>()
                                .getPlacePredictions(value);
                            // Generate wilayah strategis suggestions
                            context
                                .read<LocationProvider>()
                                .generateSuggestionsOnly(value);
                            // Reset flag setelah selesai
                            _isUserTyping = false;
                          });
                        } else {
                          // Clear suggestions when empty
                          context
                              .read<LocationProvider>()
                              .clearSearchSuggestions();
                          _isUserTyping = false;
                        }
                      },
                      onTap: () {
                        setState(() {
                          _showSuggestions = _searchController.text.isNotEmpty;
                        });
                      },
                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          context
                              .read<LocationProvider>()
                              .searchLocation(value);
                          _searchFocusNode.unfocus();
                          setState(() {
                            _showSuggestions = false;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Quick search suggestions - Dynamic from API
                  Consumer<LocationProvider>(
                    builder: (context, locationProvider, child) {
                      return PopupMenuButton<String>(
                        icon: const Icon(Icons.location_city,
                            color: AppTheme.primaryRed),
                        onSelected: (String location) {
                          _searchController.text = location;
                          // Use the new selectWilayahStrategis method
                          locationProvider.selectWilayahStrategis(location);
                        },
                        itemBuilder: (BuildContext context) {
                          // Use wilayah strategis from API if available
                          if (locationProvider.wilayahStrategis.isNotEmpty) {
                            return locationProvider.wilayahStrategis
                                .map((wilayah) => PopupMenuItem(
                                      value: wilayah.nama,
                                      child: Row(
                                        children: [
                                          const Icon(Icons.star,
                                              size: 18,
                                              color: AppTheme.primaryRed),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  wilayah.nama,
                                                  style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                ),
                                                if (wilayah.alamat.isNotEmpty)
                                                  Text(
                                                    wilayah.alamat,
                                                    style: const TextStyle(
                                                        fontSize: 12,
                                                        color: AppTheme.grey),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ))
                                .toList();
                          } else {
                            // Fallback static menu items if API data not available
                            return [
                              const PopupMenuItem(
                                value: 'Balai Kota Surabaya',
                                child: Row(
                                  children: [
                                    Icon(Icons.location_city,
                                        size: 18, color: AppTheme.primaryRed),
                                    SizedBox(width: 8),
                                    Text('Balai Kota Surabaya'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'Tugu Pahlawan Surabaya',
                                child: Row(
                                  children: [
                                    Icon(Icons.account_balance,
                                        size: 18, color: AppTheme.primaryRed),
                                    SizedBox(width: 8),
                                    Text('Tugu Pahlawan'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'Jembatan Suramadu',
                                child: Row(
                                  children: [
                                    Icon(Icons.construction,
                                        size: 18, color: AppTheme.primaryRed),
                                    SizedBox(width: 8),
                                    Text('Jembatan Suramadu'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'Terminal Bungurasih Surabaya',
                                child: Row(
                                  children: [
                                    Icon(Icons.directions_bus,
                                        size: 18, color: AppTheme.primaryRed),
                                    SizedBox(width: 8),
                                    Text('Terminal Bungurasih'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'Stasiun Gubeng Surabaya',
                                child: Row(
                                  children: [
                                    Icon(Icons.train,
                                        size: 18, color: AppTheme.primaryRed),
                                    SizedBox(width: 8),
                                    Text('Stasiun Gubeng'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'Bandara Juanda Surabaya',
                                child: Row(
                                  children: [
                                    Icon(Icons.flight,
                                        size: 18, color: AppTheme.primaryRed),
                                    SizedBox(width: 8),
                                    Text('Bandara Juanda'),
                                  ],
                                ),
                              ),
                            ];
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),

            // Search suggestions
            Consumer<LocationProvider>(
              builder: (context, locationProvider, child) {
                // Show suggestions if text field has content
                if (_showSuggestions) {
                  List<Widget> suggestionItems = [];

                  // Add Places API predictions
                  if (locationProvider.placePredictions.isNotEmpty) {
                    suggestionItems.addAll(
                      locationProvider.placePredictions.map((prediction) {
                        return ListTile(
                          leading: const Icon(Icons.location_on,
                              color: AppTheme.primaryRed, size: 20),
                          title: Text(
                            prediction.mainText,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            prediction.secondaryText,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.grey),
                          ),
                          onTap: () {
                            _searchController.text = prediction.description;
                            locationProvider
                                .searchLocationByPlaceId(prediction.placeId);
                            _searchFocusNode.unfocus();
                            setState(() {
                              _showSuggestions = false;
                            });
                          },
                        );
                      }).toList(),
                    );
                  }

                  // Add wilayah strategis suggestions if search query matches
                  if (locationProvider.searchSuggestions.isNotEmpty) {
                    suggestionItems.addAll(
                      locationProvider.searchSuggestions.map((suggestion) {
                        // Find the corresponding wilayah strategis for detailed info
                        var wilayah = locationProvider.wilayahStrategis
                            .where((w) => w.nama == suggestion)
                            .firstOrNull;

                        return ListTile(
                          leading: const Icon(Icons.star,
                              color: Colors.orange, size: 20),
                          title: Text(
                            suggestion,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          subtitle: wilayah != null && wilayah.alamat.isNotEmpty
                              ? Text(
                                  'Wilayah Strategis • ${wilayah.alamat}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppTheme.grey),
                                )
                              : const Text(
                                  'Wilayah Strategis',
                                  style: TextStyle(
                                      fontSize: 12, color: AppTheme.grey),
                                ),
                          onTap: () {
                            _searchController.text = suggestion;
                            locationProvider.selectWilayahStrategis(suggestion);
                            _searchFocusNode.unfocus();
                            setState(() {
                              _showSuggestions = false;
                            });
                          },
                        );
                      }).toList(),
                    );
                  }

                  // Show suggestions container if we have any suggestions
                  if (suggestionItems.isNotEmpty) {
                    return Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        children: suggestionItems,
                      ),
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),

            // Map
            Expanded(
              child: Consumer<LocationProvider>(
                builder: (context, locationProvider, child) {
                  return Stack(
                    children: [
                      // Simple solution: Use Container with proper constraints
                      SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                        child: GoogleMap(
                          onMapCreated: locationProvider.onMapCreated,
                          initialCameraPosition: const CameraPosition(
                            target: LocationProvider.defaultLocation,
                            zoom: 12.0,
                          ),
                          markers: locationProvider.markers,
                          myLocationEnabled: false,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          mapToolbarEnabled: false,
                          // Enable all gestures for smooth interaction
                          zoomGesturesEnabled: true,
                          scrollGesturesEnabled: true,
                          tiltGesturesEnabled: true,
                          rotateGesturesEnabled: true,
                          // Map type
                          mapType: locationProvider.mapType,
                          // Optimize for performance
                          trafficEnabled: false,
                          buildingsEnabled: false,
                          // Min and max zoom levels
                          minMaxZoomPreference:
                              const MinMaxZoomPreference(10.0, 18.0),
                          // Performance optimizations
                          compassEnabled: false,
                          indoorViewEnabled: false,
                          liteModeEnabled: false,
                        ),
                      ),

                      // Loading indicator
                      if (locationProvider.isLoading)
                        Container(
                          color: Colors.black26,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryRed,
                            ),
                          ),
                        ),

                      // Error message dengan kondisi if
                      if (locationProvider.errorMessage != null &&
                          locationProvider.errorMessage!.isNotEmpty)
                        Positioned(
                          top: locationProvider.currentPosition != null
                              ? 80
                              : 16,
                          left: 16,
                          right: 16,
                          child: Material(
                            color: Colors.transparent,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      locationProvider.errorMessage!,
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      locationProvider.clearError();
                                    },
                                    icon: const Icon(Icons.close,
                                        color: Colors.red, size: 18),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 24,
                                      minHeight: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      // Zoom controls
                      Positioned(
                        bottom: 120,
                        right: 16,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Zoom in button
                            FloatingActionButton(
                              mini: true,
                              heroTag: "zoom_in",
                              backgroundColor: Colors.white,
                              onPressed: () {
                                locationProvider.zoomIn();
                              },
                              child: const Icon(
                                Icons.add,
                                color: AppTheme.primaryRed,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Zoom out button
                            FloatingActionButton(
                              mini: true,
                              heroTag: "zoom_out",
                              backgroundColor: Colors.white,
                              onPressed: () {
                                locationProvider.zoomOut();
                              },
                              child: const Icon(
                                Icons.remove,
                                color: AppTheme.primaryRed,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // My location button
                            FloatingActionButton(
                              mini: true,
                              heroTag: "my_location",
                              backgroundColor: Colors.white,
                              onPressed: () {
                                locationProvider.getCurrentLocation();
                              },
                              child: const Icon(
                                Icons.my_location,
                                color: AppTheme.primaryRed,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Map type button
                      Positioned(
                        bottom: 120,
                        left: 16,
                        child: FloatingActionButton(
                          mini: true,
                          heroTag: "map_type",
                          backgroundColor: Colors.white,
                          onPressed: () {
                            _showMapTypeDialog(context, locationProvider);
                          },
                          child: const Icon(
                            Icons.layers,
                            color: AppTheme.primaryRed,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Selected location info and confirm button
            Consumer<LocationProvider>(
              builder: (context, locationProvider, child) {
                final selectedInfo = locationProvider.getSelectedLocationInfo();

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selectedInfo != null) ...[
                        Text(
                          locationProvider.selectedPosition != null
                              ? 'Lokasi Dipilih:'
                              : 'Lokasi Terkini:',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryRed.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.primaryRed.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedInfo['address'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.darkGrey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Lat: ${selectedInfo['latitude'].toStringAsFixed(6)}, Lng: ${selectedInfo['longitude'].toStringAsFixed(6)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Confirm button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              widget.onLocationSelected(
                                selectedInfo['address'],
                                selectedInfo['latitude'],
                                selectedInfo['longitude'],
                              );
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: const Text(
                              'Konfirmasi Lokasi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Show map type selection dialog
  void _showMapTypeDialog(
      BuildContext context, LocationProvider locationProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Tipe Peta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.map),
              title: const Text('Normal'),
              onTap: () {
                locationProvider.changeMapType(MapType.normal);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.satellite),
              title: const Text('Satelit'),
              onTap: () {
                locationProvider.changeMapType(MapType.satellite);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.layers),
              title: const Text('Hybrid'),
              onTap: () {
                locationProvider.changeMapType(MapType.hybrid);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.terrain),
              title: const Text('Terrain'),
              onTap: () {
                locationProvider.changeMapType(MapType.terrain);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
