import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class UbicacionSeleccionada {
  final double latitud;
  final double longitud;

  const UbicacionSeleccionada({
    required this.latitud,
    required this.longitud,
  });

  String get textoCoordenadas =>
      '${latitud.toStringAsFixed(5)}, ${longitud.toStringAsFixed(5)}';
}

class SelectorMapaScreen extends StatefulWidget {
  final double? latitudInicial;
  final double? longitudInicial;

  const SelectorMapaScreen({
    super.key,
    this.latitudInicial,
    this.longitudInicial,
  });

  @override
  State<SelectorMapaScreen> createState() => _SelectorMapaScreenState();
}

class _SelectorMapaScreenState extends State<SelectorMapaScreen> {
  final MapController _mapController = MapController();
  late LatLng _punto;
  bool _cargandoGps = false;

  @override
  void initState() {
    super.initState();
    _punto = LatLng(
      widget.latitudInicial ?? -39.2767,
      widget.longitudInicial ?? -71.9744,
    );
  }

  Future<void> _irAMiUbicacionGps() async {
    setState(() => _cargandoGps = true);
    try {
      final servicioActivo = await Geolocator.isLocationServiceEnabled();
      if (!servicioActivo) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Activa el GPS del teléfono.')),
          );
        }
        return;
      }

      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied ||
          permiso == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Permiso de ubicación denegado en Android.')),
          );
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
        const LocationSettings(accuracy: LocationAccuracy.high),
      );

      final nuevo = LatLng(pos.latitude, pos.longitude);
      setState(() => _punto = nuevo);
      _mapController.move(nuevo, 16);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo obtener GPS: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargandoGps = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubicación de la Obra'),
        actions: [
          IconButton(
            tooltip: 'Capturar mi GPS actual',
            onPressed: _cargandoGps ? null : _irAMiUbicacionGps,
            icon: _cargandoGps
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _punto,
              initialZoom: widget.latitudInicial != null ? 16 : 13,
              onTap: (_, latLng) {
                setState(() => _punto = latLng);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'cl.cubrika.cubrika',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _punto,
                    width: 48,
                    height: 48,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 46,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              color: Colors.white.withValues(alpha: 0.94),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.touch_app, size: 18, color: Colors.blueGrey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Toca el mapa para mover el pin o usa el GPS.\nCoord: ${_punto.latitude.toStringAsFixed(5)}, ${_punto.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: Row(
              children: [
                FloatingActionButton.small(
                  heroTag: 'gps_btn',
                  onPressed: _cargandoGps ? null : _irAMiUbicacionGps,
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(
                          context,
                          UbicacionSeleccionada(
                            latitud: _punto.latitude,
                            longitud: _punto.longitude,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('CONFIRMAR UBICACIÓN'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}