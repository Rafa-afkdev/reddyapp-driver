import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_theme.dart';

class DeliveryMapPage extends StatefulWidget {
  final String? initialAddress;

  const DeliveryMapPage({super.key, this.initialAddress});

  @override
  State<DeliveryMapPage> createState() => _DeliveryMapPageState();
}

class _DeliveryMapPageState extends State<DeliveryMapPage> {
  late TextEditingController _addressController;
  GoogleMapController? _mapController;
  LatLng _currentLocation = const LatLng(-17.3935, -66.1570); // Cochabamba, Bolivia por defecto
  Set<Marker> _markers = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: widget.initialAddress);
    if (widget.initialAddress != null && widget.initialAddress!.isNotEmpty) {
      _searchAddress();
    }
  }

  Future<void> _searchAddress() async {
    String address = _addressController.text.trim();
    if (address.isEmpty || address == 'No especificado') return;

    setState(() {
      _isLoading = true;
    });

    // Si la dirección no contiene la ciudad, añadimos Cochabamba, Bolivia para mejorar la búsqueda
    if (!address.toLowerCase().contains('cochabamba') && !address.toLowerCase().contains('bolivia')) {
      address = "$address, Cochabamba, Bolivia";
    }

    print('Buscando dirección: $address');

    try {
      List<Location> locations = await locationFromAddress(address)
          .timeout(const Duration(seconds: 15));
      
      if (locations.isNotEmpty) {
        final loc = locations.first;
        print('Ubicación encontrada: ${loc.latitude}, ${loc.longitude}');
        _updateLocation(LatLng(loc.latitude, loc.longitude), _addressController.text);
      } else {
        print('No se encontraron localizaciones para: $address');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se encontró ninguna ubicación para esa dirección.')),
        );
      }
    } catch (e) {
      print('Error en geocoding: $e');
      String errorMsg = 'Error al buscar la dirección';
      if (e is TimeoutException) {
        errorMsg = 'La búsqueda tardó demasiado. Revisa tu conexión.';
      } else {
        errorMsg = 'Error: $e';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onMapTap(LatLng latLng) async {
    setState(() {
      _isLoading = true;
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final address = "${p.street}, ${p.locality}, ${p.country}";
        _addressController.text = address;
        _updateLocation(latLng, address);
      }
    } catch (e) {
      _updateLocation(latLng, "Coordenadas: ${latLng.latitude}, ${latLng.longitude}");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updateLocation(LatLng latLng, String address) {
    setState(() {
      _currentLocation = latLng;
      _markers = {
        Marker(
          markerId: const MarkerId('destination'),
          position: latLng,
          infoWindow: InfoWindow(title: 'Destino', snippet: address),
        ),
      };
    });

    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: latLng, zoom: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Reparto'),
        backgroundColor: AppTheme.blanco,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.negroTexto),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      hintText: 'Ingresa la dirección de destino',
                      prefixIcon: const Icon(Icons.location_on_rounded, color: AppTheme.rojoPrimario),
                      suffixIcon: _isLoading 
                        ? const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : IconButton(
                            icon: const Icon(Icons.search_rounded, color: AppTheme.rojoPrimario),
                            onPressed: _searchAddress,
                          ),
                    ),
                    onSubmitted: (_) => _searchAddress(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation,
                    zoom: 14,
                  ),
                  onMapCreated: (controller) => _mapController = controller,
                  onTap: _onMapTap,
                  markers: _markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false, // Lo manejamos con nuestro botón personalizado
                  zoomControlsEnabled: false,
                ),
                if (_isLoading)
                  Container(
                    color: Colors.black12,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                // Botón de mi ubicación actual
                Positioned(
                  right: 16,
                  bottom: 90,
                  child: FloatingActionButton(
                    heroTag: 'my_location',
                    onPressed: _getCurrentLocation,
                    backgroundColor: Colors.white,
                    mini: true,
                    child: const Icon(Icons.my_location_rounded, color: AppTheme.rojoPrimario),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Aquí se podría guardar la dirección o volver con el resultado
          Navigator.pop(context, _addressController.text);
        },
        label: const Text('Confirmar Destino'),
        icon: const Icon(Icons.check_circle_rounded),
        backgroundColor: AppTheme.rojoPrimario,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Permiso de ubicación denegado';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Los permisos de ubicación están permanentemente denegados';
      }

      final position = await Geolocator.getCurrentPosition();
      final latLng = LatLng(position.latitude, position.longitude);
      
      _onMapTap(latLng);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo obtener la ubicación: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}
