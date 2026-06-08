import 'package:flutter/material.dart';
import 'custom_app_bar.dart';
import 'page_header.dart';
import 'custom_drawer.dart';
import 'services/api_service.dart';
import 'album_detalle_screen.dart';

class ProyectosScreen extends StatefulWidget {
  final bool isStandalone;
  const ProyectosScreen({Key? key, this.isStandalone = false}) : super(key: key);

  @override
  State<ProyectosScreen> createState() => _ProyectosScreenState();
}

class _ProyectosScreenState extends State<ProyectosScreen> {
  List<ProyectoItem> _proyectos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarProyectos();
  }

  Future<void> _cargarProyectos() async {
    final data = await ApiService.obtenerProyectos();
    setState(() {
      _proyectos = data.map((json) => ProyectoItem(
        json['id'] ?? 0,
        json['titulo'] ?? '',
        json['descripcion'] ?? '',
        json['imageUrl'] ?? 'https://via.placeholder.com/400x300?text=Sin+Imagen',
        json['categoria'] ?? 'TODOS',
      )).toList();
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: "NUESTROS PROYECTOS",
              subtitle: "Explora una selección de proyectos de cocina, baño y reforma integral realizados en Valencia.",
              imageUrl: "https://images.unsplash.com/photo-1503387762-592deb58ef4e",
            ),
            if (widget.isStandalone)
              Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B4332).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.arrow_back, color: Color(0xFF1B4332), size: 18),
                          SizedBox(width: 8),
                          Text(
                            "Volver",
                            style: TextStyle(
                              color: Color(0xFF1B4332), 
                              fontSize: 16, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Galería
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator(color: Color(0xFF1B4332)))
                  else if (_proyectos.isEmpty)
                    const Center(child: Text("No hay proyectos disponibles."))
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = isDesktop ? 4 : (constraints.maxWidth > 600 ? 3 : 2);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: 0.8,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 30,
                          ),
                          itemCount: _proyectos.length,
                          itemBuilder: (context, index) {
                            return _buildProyectoCard(context, _proyectos[index]);
                          },
                        );
                      },
                    ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProyectoCard(BuildContext context, ProyectoItem item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AlbumDetalleScreen(
              albumId: item.id,
              albumTitulo: item.titulo,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                child: Image.network(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade300),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titulo.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF23252A)),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        item.descripcion,
                        style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.5),
                        overflow: TextOverflow.fade,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProyectoItem {
  final int id;
  final String titulo;
  final String descripcion;
  final String imageUrl;
  final String categoria;

  ProyectoItem(this.id, this.titulo, this.descripcion, this.imageUrl, this.categoria);
}
