import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'custom_app_bar.dart';
import 'presupuesto_screen.dart';
import 'proyectos_screen.dart';
import 'custom_drawer.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determine if it's desktop width to adjust padding
    final bool isDesktop = MediaQuery.of(context).size.width > 900;
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(backgroundColor: Color(0xFF1B4332)),
      drawer: const CustomDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final Uri url = Uri.parse('https://wa.me/34606939035');
          if (!await launchUrl(url)) {
            debugPrint('No se pudo abrir WhatsApp');
          }
        },
        backgroundColor: const Color(0xFF25D366),
        child: const FaIcon(FontAwesomeIcons.whatsapp, size: 35, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Hero section
            Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 550,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFF333333),
                    image: DecorationImage(
                      image: NetworkImage("https://images.unsplash.com/photo-1600585154340-be6161a56a0c"), // Living room placeholder
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
                    ),
                  ),
                ),
                Positioned(
                  left: isDesktop ? MediaQuery.of(context).size.width * 0.15 : 20,
                  child: SizedBox(
                    width: isDesktop ? 600 : MediaQuery.of(context).size.width * 0.8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "CALIDAD Y SERVICIO",
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          "Confiar en Pro Reformas Valencia, es tener la completa\nseguridad de poder escoger la solución que mejor se\nadapte a las exigencias de cada situación.",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const PresupuestoScreen()),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6A8671),
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40),
                                ),
                              ),
                              child: const Text(
                                "SOLICITAR PRESUPUESTO",
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ProyectosScreen(isStandalone: true)),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40),
                                  side: const BorderSide(color: Colors.white, width: 2),
                                ),
                              ),
                              child: const Text(
                                "VER PROYECTOS",
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 80),

            // 2. Proyectos Integrales section
            const Center(
              child: Text(
                "PROYECTOS INTEGRALES",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF23252A)),
              ),
            ),
            const SizedBox(height: 15),
            Center(child: _buildDottedLine()),
            const SizedBox(height: 50),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? MediaQuery.of(context).size.width * 0.15 : 20.0),
              child: isDesktop 
                ? Row(
                    children: [
                      Expanded(child: _buildProjectCard(context, "REFORMA DE COCINA", "Ya puede realizar la Reforma Integral de su Cocina, al mejor Precio de Valencia y con las máximas Garantías.", "https://images.unsplash.com/photo-1556910103-1c02745aae4d")),
                      const SizedBox(width: 30),
                      Expanded(child: _buildProjectCard(context, "REFORMA INTEGRAL", "Si está pensando en montar su propio negocio o renovar el que ya tiene, le ayudamos en todo el proceso.", "https://images.unsplash.com/photo-1497366216548-37526070297c")),
                      const SizedBox(width: 30),
                      Expanded(child: _buildProjectCard(context, "REFORMA DE BAÑO", "Reforma Integral de su baño con las máximas calidades y una ejecución profesional.", "https://images.unsplash.com/photo-1584622650111-993a426fbf0a")),
                    ],
                  )
                : Column(
                    children: [
                      _buildProjectCard(context, "REFORMA DE COCINA", "Ya puede realizar la Reforma Integral de su Cocina, al mejor Precio de Valencia y con las máximas Garantías.", "https://images.unsplash.com/photo-1556910103-1c02745aae4d"),
                      const SizedBox(height: 30),
                      _buildProjectCard(context, "REFORMA INTEGRAL", "Si está pensando en montar su propio negocio o renovar el que ya tiene, le ayudamos en todo el proceso.", "https://images.unsplash.com/photo-1497366216548-37526070297c"),
                      const SizedBox(height: 30),
                      _buildProjectCard(context, "REFORMA DE BAÑO", "Reforma Integral de su baño con las máximas calidades y una ejecución profesional.", "https://images.unsplash.com/photo-1584622650111-993a426fbf0a"),
                    ],
                  ),
            ),
            const SizedBox(height: 50),
            Center(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProyectosScreen(isStandalone: true)),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF6A8671),
                  side: const BorderSide(color: Color(0xFF6A8671), width: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                ),
                child: const Text("VER TODOS LOS PROYECTOS", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
            const SizedBox(height: 80),

            // 3. Nuestro Compromiso section
            const Center(
              child: Text(
                "NUESTRO COMPROMISO",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF23252A)),
              ),
            ),
            const SizedBox(height: 15),
            Center(child: _buildDottedLine()),
            const SizedBox(height: 50),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? MediaQuery.of(context).size.width * 0.15 : 20.0),
              child: isDesktop 
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          height: 550,
                          color: Colors.grey[200],
                          child: Image.network("https://images.unsplash.com/photo-1556909114-f6e7ad7d3136", fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.image, size: 50, color: Colors.white54)),
                        ),
                      ),
                      const SizedBox(width: 80),
                      Expanded(
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            _buildCompromisoItem(Icons.check, "CALIDAD", "Nos esforzamos para ofrecer calidad, con\nprofesionalidad y seriedad, y el objetivo de\nganarnos la confianza que cada uno de nuestros\nclientes deposita en nosotros."),
                            const SizedBox(height: 50),
                            _buildCompromisoItem(Icons.architecture, "SERVICIO", "Ofrecemos una gran variedad de servicios a su\ndisposición, todos ellos personalizados y\nadaptados a las necesidades concretas de cada\ncliente."),
                            const SizedBox(height: 50),
                            _buildCompromisoItem(Icons.euro, "PRECIO", "Los mejores proveedores con materiales de\ncalidad a precios muy asequibles. Reducimos\nnuestras tarifas y ofrecemos presupuestos\najustados."),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Container(
                        height: 350,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: Image.network("https://images.unsplash.com/photo-1556909114-f6e7ad7d3136", fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.image, size: 50, color: Colors.white54)),
                      ),
                      const SizedBox(height: 40),
                      _buildCompromisoItem(Icons.check, "CALIDAD", "Nos esforzamos para ofrecer calidad, con profesionalidad y seriedad, y el objetivo de ganarnos la confianza que cada uno de nuestros clientes deposita en nosotros."),
                      const SizedBox(height: 30),
                      _buildCompromisoItem(Icons.architecture, "SERVICIO", "Ofrecemos una gran variedad de servicios a su disposición, todos ellos personalizados y adaptados a las necesidades concretas de cada cliente."),
                      const SizedBox(height: 30),
                      _buildCompromisoItem(Icons.euro, "PRECIO", "Los mejores proveedores con materiales de calidad a precios muy asequibles. Reducimos nuestras tarifas y ofrecemos presupuestos ajustados."),
                    ],
                  ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectCard(BuildContext context, String title, String description, String imageUrl) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF202326), // Dark neutral
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            child: Container(
              height: 220,
              color: Colors.grey,
              child: Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.image, size: 50, color: Colors.white54)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
            child: Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                const SizedBox(height: 25),
                _buildSmallDottedLine(),
                const SizedBox(height: 25),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDottedLine() {
    return Container(
      width: 60,
      height: 4,
      color: const Color(0xFF23252A),
    );
  }

  Widget _buildSmallDottedLine() {
    return Container(
      width: 40,
      height: 3,
      color: const Color(0xFF6A8671),
    );
  }

  Widget _buildCompromisoItem(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF6A8671), width: 2),
            color: Colors.white,
          ),
          child: Center(
            child: Icon(icon, size: 45, color: const Color(0xFF6A8671)),
          ),
        ),
        const SizedBox(width: 30),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF23252A)),
              ),
              const SizedBox(height: 16),
              Text(
                description,
                style: const TextStyle(fontSize: 15, color: Colors.black54, height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
