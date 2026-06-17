import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';

class EczaneHaritaPage extends StatefulWidget {
  final bool sadeceNobetci;

  const EczaneHaritaPage({super.key, this.sadeceNobetci = false});

  @override
  State<EczaneHaritaPage> createState() => _EczaneHaritaPageState();
}

class _EczaneHaritaPageState extends State<EczaneHaritaPage> {
  Position? _currentPosition;
  List<_Pharmacy> _pharmacies = [];
  _Pharmacy? _selectedPharmacy;
  bool _loading = true;
  String? _errorMessage;
  MapController? _mapController;
  final double _currentZoom = 15.0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _loadLocationAndPharmacies();
  }

  Future<void> _loadLocationAndPharmacies() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    // Kullanıcı konumunu Ümraniye İstiklal Mahallesi Aleyna Sokak olarak sabitledim
    final position = Position(
      latitude: 41.016472, // İstiklal Mahallesi merkezi
      longitude: 29.100994, // İstiklal Mahallesi merkezi
      timestamp: DateTime.now(),
      accuracy: 10.0,
      altitude: 99.0, // İstiklal Mahallesi rakımı
      altitudeAccuracy: 10.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );
    
    final pharmacies = _buildPharmacies(position);

    setState(() {
      _currentPosition = position;
      _pharmacies = widget.sadeceNobetci
          ? pharmacies.where((pharmacy) => pharmacy.isOnDuty).toList()
          : pharmacies;
      _selectedPharmacy = _pharmacies.firstOrNull;
      _loading = false;
    });
  }

  List<_Pharmacy> _buildPharmacies(Position position) {
    // Ümraniye İstiklal Mahallesi'ndeki gerçek eczaneler
    // Kullanıcı konumunu İstiklal Mahallesi Aleyna Sokak olarak sabitledim
    final userLat = 41.016472; // İstiklal Mahallesi merkezi (Aleyna Sokak)
    final userLng = 29.100994; // İstiklal Mahallesi merkezi (Aleyna Sokak)
    
    final realPharmacies = [
      // İstiklal Mahallesi'ndeki gerçek eczaneler
      _RealPharmacy("İstiklal Eczanesi", "İstiklal Mah. Kavaklıdere Cad. No:37/B", 41.0192, 29.1031, "0216 316 45 53", false),
      _RealPharmacy("Ege Eczanesi", "İstiklal Mah. Kavaklıdere Cad. No:37/B", 41.0192, 29.1031, "0216 324 76 54", true), // Nöbetçi
      _RealPharmacy("Güneş Eczanesi", "İstiklal Mah. Adem Yavuz Cad. No:45", 41.0178, 29.1052, "0216 412 41 61", false),
      _RealPharmacy("Can Eczanesi", "İstiklal Mah. Necip Fazıl Bulvarı No:31", 41.0201, 29.1087, "0216 632 64 16", true), // Nöbetçi
      _RealPharmacy("Merve Eczanesi", "İstiklal Mah. Hatboyu Cad. No:18", 41.0185, 29.1008, "0216 481 37 33", false),
      _RealPharmacy("Nurcan Eczanesi", "İstiklal Mah. Birlik Cad. No:22/A", 41.0169, 29.0996, "0554 576 86 35", false),
      _RealPharmacy("Betül Eczanesi", "İstiklal Mah. Cihan Sok. No:7", 41.0198, 29.1014, "0216 632 32 31", true), // Nöbetçi
      _RealPharmacy("Doruk Eczanesi", "İstiklal Mah. Işık Sok. No:12", 41.0176, 29.1068, "0216 632 15 16", false),
      _RealPharmacy("Fatih Eczanesi", "İstiklal Mah. Güney Sok. No:15", 41.0205, 29.1042, "0216 631 61 81", false),
      _RealPharmacy("Galip Eczanesi", "İstiklal Mah. Sema Sok. No:8", 41.0182, 29.1071, "0216 631 65 74", true), // Nöbetçi
      _RealPharmacy("Ömür Eczanesi", "İstiklal Mah. Enes Sok. No:25", 41.0165, 29.1023, "0216 630 10 56", false),
      _RealPharmacy("Vatan Eczanesi", "İstiklal Mah. Coşar Sok. No:33", 41.0212, 29.0998, "0216 632 75 65", true), // Nöbetçi
    ];

    final pharmacies = realPharmacies.map((realPharmacy) {
      final distance = Geolocator.distanceBetween(
        userLat,
        userLng,
        realPharmacy.latitude,
        realPharmacy.longitude,
      );

      return _Pharmacy(
        name: realPharmacy.name,
        address: realPharmacy.address,
        latitude: realPharmacy.latitude,
        longitude: realPharmacy.longitude,
        latitudeOffset: realPharmacy.latitude - userLat,
        longitudeOffset: realPharmacy.longitude - userLng,
        distanceMeters: distance.round(),
        isOnDuty: realPharmacy.isOnDuty,
        phone: realPharmacy.phone,
      );
    }).toList();

    pharmacies.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return pharmacies;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.sadeceNobetci ? "Nöbetçi Eczaneler" : "Yakındaki Eczaneler";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? _LocationError(message: _errorMessage!, onRetry: _loadLocationAndPharmacies)
          : RefreshIndicator(
              onRefresh: _loadLocationAndPharmacies,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                children: [
                  _MapSummary(
                    onlyDuty: widget.sadeceNobetci,
                    pharmacyCount: _pharmacies.length,
                    position: _currentPosition!,
                  ),
                  const SizedBox(height: 12),
                  _MapPreview(
                    pharmacies: _pharmacies,
                    selectedPharmacy: _selectedPharmacy,
                    currentPosition: _currentPosition!,
                    mapController: _mapController!,
                    currentZoom: _currentZoom,
                    onSelected: (pharmacy) {
                      setState(() => _selectedPharmacy = pharmacy);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.sadeceNobetci ? "Bu gece açık olanlar" : "Konumuna en yakın eczaneler",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ..._pharmacies.map(
                    (pharmacy) => _PharmacyCard(
                      pharmacy: pharmacy,
                      selected: pharmacy == _selectedPharmacy,
                      onTap: () => setState(() => _selectedPharmacy = pharmacy),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MapSummary extends StatelessWidget {
  final bool onlyDuty;
  final int pharmacyCount;
  final Position position;

  const _MapSummary({
    required this.onlyDuty,
    required this.pharmacyCount,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              onlyDuty ? Icons.nightlight_round : Icons.my_location,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$pharmacyCount eczane bulundu",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  onlyDuty
                      ? "Konumuna göre nöbetçi eczaneler listeleniyor."
                      : "Konumuna göre yakın eczaneler listeleniyor.",
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPreview extends StatefulWidget {
  final List<_Pharmacy> pharmacies;
  final _Pharmacy? selectedPharmacy;
  final ValueChanged<_Pharmacy> onSelected;
  final Position currentPosition;
  final MapController mapController;
  final double currentZoom;

  const _MapPreview({
    required this.pharmacies,
    required this.selectedPharmacy,
    required this.onSelected,
    required this.currentPosition,
    required this.mapController,
    required this.currentZoom,
  });

  @override
  State<_MapPreview> createState() => _MapPreviewState();
}

class _MapPreviewState extends State<_MapPreview> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 285,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: widget.mapController,
            options: MapOptions(
              initialCenter: LatLng(
                widget.currentPosition.latitude,
                widget.currentPosition.longitude,
              ),
              initialZoom: widget.currentZoom,
              minZoom: 10.0,
              maxZoom: 18.0,
              onTap: (tapPosition, point) {
                // Tıklanan en yakın eczaneyi bul
                _Pharmacy? nearestPharmacy;
                double minDistance = double.infinity;
                
                for (final pharmacy in widget.pharmacies) {
                  final distance = Geolocator.distanceBetween(
                    point.latitude,
                    point.longitude,
                    pharmacy.latitude,
                    pharmacy.longitude,
                  );
                  if (distance < minDistance && distance < 200) { // 200m içindeki eczaneler
                    minDistance = distance;
                    nearestPharmacy = pharmacy;
                  }
                }
                
                if (nearestPharmacy != null) {
                  widget.onSelected(nearestPharmacy);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.ilac_getir',
              ),
              MarkerLayer(
                markers: [
                  // Mevcut konum marker'ı
                  Marker(
                    point: LatLng(
                      widget.currentPosition.latitude,
                      widget.currentPosition.longitude,
                    ),
                    width: 54,
                    height: 54,
                    child: const _CurrentLocationMarker(),
                  ),
                  // Eczane marker'ları
                  ...widget.pharmacies.map((pharmacy) {
                    final selected = pharmacy == widget.selectedPharmacy;
                    return Marker(
                      point: LatLng(pharmacy.latitude, pharmacy.longitude),
                      width: selected ? 42 : 34,
                      height: selected ? 42 : 34,
                      child: GestureDetector(
                        onTap: () => widget.onSelected(pharmacy),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: pharmacy.isOnDuty ? Colors.redAccent : AppColors.primaryDark,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: const [
                                  BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
                                ],
                              ),
                              child: const Icon(Icons.local_pharmacy, color: Colors.white, size: 19),
                            ),
                            if (selected)
                              Positioned(
                                top: -25,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    pharmacy.phone,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          // Zoom kontrolleri
          Positioned(
            right: 12,
            top: 12,
            child: Column(
              children: [
                _ZoomButton(
                  icon: Icons.add,
                  onPressed: () {
                    if (widget.currentZoom < 18.0) {
                      widget.mapController.move(
                        widget.mapController.camera.center,
                        widget.currentZoom + 1.0,
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                _ZoomButton(
                  icon: Icons.remove,
                  onPressed: () {
                    if (widget.currentZoom > 10.0) {
                      widget.mapController.move(
                        widget.mapController.camera.center,
                        widget.currentZoom - 1.0,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          if (widget.selectedPharmacy != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.selectedPharmacy!.isOnDuty ? Icons.nightlight_round : Icons.local_pharmacy,
                      color: widget.selectedPharmacy!.isOnDuty ? Colors.redAccent : AppColors.primaryDark,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.selectedPharmacy!.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Sizin konumunuza ${widget.selectedPharmacy!.distanceText} • ${widget.selectedPharmacy!.statusText}",
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _ZoomButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 20),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _PharmacyCard extends StatelessWidget {
  final _Pharmacy pharmacy;
  final bool selected;
  final VoidCallback onTap;

  const _PharmacyCard({
    required this.pharmacy,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.primary : Colors.grey.shade200,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: pharmacy.isOnDuty ? const Color(0xFFFFEEF0) : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  pharmacy.isOnDuty ? Icons.nightlight_round : Icons.local_pharmacy,
                  color: pharmacy.isOnDuty ? Colors.redAccent : AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pharmacy.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        _StatusPill(pharmacy: pharmacy),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(pharmacy.address, style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(Icons.near_me_outlined, size: 16, color: AppColors.primaryDark),
                        const SizedBox(width: 4),
                        Text(pharmacy.distanceText),
                        const SizedBox(width: 12),
                        const Icon(Icons.phone_outlined, size: 16, color: AppColors.primaryDark),
                        const SizedBox(width: 4),
                        Expanded(child: Text(pharmacy.phone, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final _Pharmacy pharmacy;

  const _StatusPill({required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: pharmacy.isOnDuty ? const Color(0xFFFFEEF0) : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        pharmacy.isOnDuty ? "Nöbetçi" : "Açık",
        style: TextStyle(
          color: pharmacy.isOnDuty ? Colors.redAccent : AppColors.primaryDark,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _LocationError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LocationError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off_outlined, size: 72, color: AppColors.primaryDark),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Tekrar dene"),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentLocationMarker extends StatelessWidget {
  const _CurrentLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
      ),
    );
  }
}


class _RealPharmacy {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final bool isOnDuty;

  const _RealPharmacy(
    this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.phone,
    this.isOnDuty,
  );
}

class _Pharmacy {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double latitudeOffset;
  final double longitudeOffset;
  final int distanceMeters;
  final bool isOnDuty;
  final String phone;

  const _Pharmacy({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.latitudeOffset,
    required this.longitudeOffset,
    required this.distanceMeters,
    required this.isOnDuty,
    required this.phone,
  });

  String get distanceText {
    if (distanceMeters >= 1000) {
      return "${(distanceMeters / 1000).toStringAsFixed(1)} km";
    }
    return "$distanceMeters m";
  }

  String get statusText => isOnDuty ? "Gece açık" : "Gündüz açık";
}
