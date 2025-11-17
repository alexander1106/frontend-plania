import 'dart:io' as io;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  io.File? _imageFile;
  Uint8List? _imageBytes;
  bool _isLoading = false;
  Map<String, dynamic>? _plantData;

  final picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imageFile = null;
        });
      } else {
        setState(() {
          _imageFile = io.File(pickedFile.path);
          _imageBytes = null;
        });
      }
    }
  }

  Future<void> _analyzeImage() async {
    if (_imageFile == null && _imageBytes == null) return;
    setState(() => _isLoading = true);

    final data = await ApiService.uploadImage(
      imagePath: _imageFile?.path,
      imageBytes: _imageBytes,
      filename: "leaf.jpg",
    );

    setState(() {
      _plantData = data;
      _isLoading = false;
    });
  }

  void _clearImage() {
    setState(() {
      _imageFile = null;
      _imageBytes = null;
      _plantData = null;
    });
  }

  Widget buildInfoCard(IconData icon, String title, String value) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      shadowColor: Colors.green.withOpacity(0.2),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: const Color(0xFF2D774C)),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D774C)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageWidget = _imageBytes != null
        ? Image.memory(_imageBytes!, fit: BoxFit.contain)
        : _imageFile != null
            ? Image.file(_imageFile!, fit: BoxFit.contain)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.upload_file, size: 80, color: Colors.green.shade700),
                  const SizedBox(height: 20),
                  const Text(
                    "Toca para subir una hoja",
                    style: TextStyle(fontSize: 20, color: Colors.black54),
                  ),
                ],
              );

    final detalles = _plantData?["detalles"];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Encabezado
              Row(
                children: const [
                  Icon(Icons.local_florist, color: Color(0xFF2D774C), size: 32),
                  SizedBox(width: 10),
                  Text(
                    "Identificador de Plantas",
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D774C)),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Imagen grande
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.45, // 45% de la pantalla
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    border: Border.all(color: Colors.green.shade100, width: 1.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: imageWidget,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Botones
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D774C),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    onPressed: _isLoading ? null : _analyzeImage,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text('Analizar Imagen',
                            style:
                                TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                  const SizedBox(width: 16),
                  if (_imageFile != null || _imageBytes != null)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
                      ),
                      onPressed: _clearImage,
                      child: const Text('Eliminar',
                          style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                ],
              ),
              const SizedBox(height: 24),

              // Resultados
              if (_plantData != null)
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    buildInfoCard(Icons.local_florist, "Especie",
                        _plantData!["species"] ?? 'N/A'),
                    buildInfoCard(Icons.percent, "Confianza",
                        (_plantData!["confidence"] * 100).toStringAsFixed(2) + "%"),
                    buildInfoCard(Icons.book, "Nombre común",
                        detalles?["nombres_comunes"] ?? 'N/A'),
                    buildInfoCard(Icons.map, "Región",
                        detalles?["region_nombre"] ?? 'N/A'),
                    buildInfoCard(Icons.thermostat, "Clima",
                        detalles?["region_clima"] ?? 'N/A'),
                    buildInfoCard(Icons.water_drop, "Riego",
                        detalles?["cuidados_riego"] ?? 'N/A'),
                    buildInfoCard(Icons.wb_sunny, "Luz",
                        detalles?["cuidados_luz_solar"] ?? 'N/A'),
                    buildInfoCard(Icons.device_thermostat, "Temp ideal",
                        detalles?["cuidados_temperatura_ideal"] ?? 'N/A'),
                    buildInfoCard(Icons.content_cut, "Poda",
                        detalles?["cuidados_poda"] ?? 'N/A'),
                    buildInfoCard(Icons.grass, "Abonado",
                        detalles?["cuidados_abonado"] ?? 'N/A'),
                    buildInfoCard(Icons.science, "Químicas",
                        detalles?["propiedades_quimicas"] ?? 'N/A'),
                    buildInfoCard(Icons.shopping_bag, "Usos",
                        detalles?["usos"] ?? 'N/A'),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
