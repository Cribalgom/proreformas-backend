import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'custom_app_bar.dart';
import 'page_header.dart';
import 'services/api_service.dart';
import 'custom_drawer.dart';

class ContactoScreen extends StatefulWidget {
  final bool isStandalone;
  const ContactoScreen({Key? key, this.isStandalone = false}) : super(key: key);

  @override
  State<ContactoScreen> createState() => _ContactoScreenState();
}

class _ContactoScreenState extends State<ContactoScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _asuntoController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _descripcionController.dispose();
    _asuntoController.dispose();
    super.dispose();
  }

  void _enviarFormulario() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isLoading = true);

    final datos = {
      "nombre": _nombreController.text,
      "email": _emailController.text,
      "telefono": _telefonoController.text,
      "asunto": _asuntoController.text,
      "mensaje": _descripcionController.text,
    };

    final exito = await ApiService.enviarContacto(datos);

    setState(() => _isLoading = false);

    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mensaje enviado correctamente')));
      _nombreController.clear();
      _emailController.clear();
      _telefonoController.clear();
      _descripcionController.clear();
      setState(() {
        _asuntoController.clear();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al enviar el mensaje. Inténtalo más tarde.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6), // Light grey background
      appBar: const CustomAppBar(
        backgroundColor: Color(0xFF1B4332),
      ), // Dark green
      drawer: const CustomDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: "CONTACTO",
              subtitle: "Estamos aquí para ayudarte. Escríbenos y nos pondremos en contacto.",
              imageUrl: "https://images.unsplash.com/photo-1423666639041-f56000c27a9a", // Desk / contact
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
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  const Text("INFORMACIÓN DE CONTACTO", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1, color: Color(0xFF1B4332))),
                  const SizedBox(height: 20),
                  _buildContactInfoItem(Icons.phone, "Teléfono", "+34 606 939 035\nDisponible vía WhatsApp"),
                  const SizedBox(height: 16),
                  _buildContactInfoItem(Icons.email_outlined, "Correo Electrónico", "julian.proreformasvlc@gmail.com"),
                  const SizedBox(height: 16),
                  _buildContactInfoItem(Icons.location_on_outlined, "Dirección", "C/ Torrente nº18 Valencia\n46014 Valencia, España\nLunes - Viernes: 09:00 - 18:30"),
                  const SizedBox(height: 40),
                  const Divider(color: Colors.black12, thickness: 1),
                  const SizedBox(height: 30),
                  RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.4,
                ),
                children: [
                  TextSpan(text: "¿Tienes un proyecto de "),
                  TextSpan(
                    text: "reforma en mente? ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  TextSpan(
                    text:
                        "Rellena el formulario y nos pondremos en contacto contigo cuanto antes.",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Nombre Field
            const Text(
              "Nombre",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF33333B),
              ),
            ),
            const SizedBox(height: 8),
            _buildTextField("Tu nombre", 
              controller: _nombreController, 
              keyboardType: TextInputType.name,
              validator: (value) => value == null || value.trim().isEmpty ? 'Este campo es obligatorio' : null,
            ),
            const SizedBox(height: 16),

            // Email Field
            const Text(
              "Correo Electrónico",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF33333B),
              ),
            ),
            const SizedBox(height: 8),
            _buildTextField("tu@email.com", 
              controller: _emailController, 
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Este campo es obligatorio';
                final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegExp.hasMatch(value)) return 'Introduce un correo electrónico válido';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Teléfono Field
            const Text(
              "Teléfono",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF33333B),
              ),
            ),
            const SizedBox(height: 8),
            _buildTextField("+34 600...", 
              controller: _telefonoController,
              keyboardType: TextInputType.phone, 
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (value.length < 9) return 'El teléfono debe tener al menos 9 dígitos';
                }
                return null; // Teléfono opcional, pero si se pone, debe tener 9 digitos
              },
            ),
            const SizedBox(height: 16),

            // Asunto Field
            const Text(
              "Asunto",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF33333B),
              ),
            ),
            const SizedBox(height: 8),
            _buildTextField("Consulta sobre reforma...", controller: _asuntoController),
            const SizedBox(height: 16),

            // Mensaje Field
            const Text(
              "Mensaje",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF33333B),
              ),
            ),
            const SizedBox(height: 8),
            _buildTextField("Cuéntanos detalles de tu proyecto...", 
              controller: _descripcionController, 
              maxLines: 4,
              validator: (value) => value == null || value.trim().isEmpty ? 'Por favor, explícanos un poco tu proyecto' : null,
            ),
            const SizedBox(height: 16),

            // Enviar Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A8B7E), // Match the greenish-gray button color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: _isLoading ? null : _enviarFormulario,
                child: _isLoading 
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text(
                  "ENVIAR MENSAJE",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, {
    TextEditingController? controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1B4332)),
        ),
      ),
    );
  }

  Widget _buildContactInfoItem(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFE2E6DF), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: const Color(0xFF7A8B7E), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF556A5B))),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
