import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'custom_app_bar.dart';
import 'custom_bottom_nav.dart';
import 'custom_drawer.dart';

class AlbumDetalleScreen extends StatefulWidget {
  final int albumId;
  final String albumTitulo;

  const AlbumDetalleScreen({
    Key? key,
    required this.albumId,
    required this.albumTitulo,
  }) : super(key: key);

  @override
  State<AlbumDetalleScreen> createState() => _AlbumDetalleScreenState();
}

class _AlbumDetalleScreenState extends State<AlbumDetalleScreen> {
  List<dynamic> _fotos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarFotos();
  }

  Future<void> _cargarFotos() async {
    final data = await ApiService.obtenerFotos(widget.albumId);
    setState(() {
      _fotos = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: const CustomAppBar(backgroundColor: Color(0xFF1B4332)),
      drawer: const CustomDrawer(),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B4332).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.arrow_back, color: Color(0xFF1B4332)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.albumTitulo.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4332),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B4332)))
                : _fotos.isEmpty
                    ? const Center(child: Text("No hay fotos en este álbum."))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          int crossAxisCount = isDesktop ? 4 : (constraints.maxWidth > 600 ? 3 : 2);
                          return GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 1.0,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: _fotos.length,
                            itemBuilder: (context, index) {
                              final foto = _fotos[index];
                              String url = foto['url'] ?? '';
                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade300),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
