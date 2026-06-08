import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'custom_app_bar.dart';
import 'page_header.dart';
import 'services/api_service.dart';
import 'custom_drawer.dart';

class PresupuestoScreen extends StatefulWidget {
  const PresupuestoScreen({Key? key}) : super(key: key);

  @override
  State<PresupuestoScreen> createState() => _PresupuestoScreenState();
}

class _ConceptoAgregado {
  final String concepto;
  final double cantidad;
  final double precioUnitario;

  _ConceptoAgregado({
    required this.concepto,
    required this.cantidad,
    required this.precioUnitario,
  });

  double get subtotal => cantidad * precioUnitario;
}

class _PresupuestoScreenState extends State<PresupuestoScreen> {
  final _formKey = GlobalKey<FormState>();
  final NumberFormat formatCurrency = NumberFormat.currency(locale: 'es_ES', symbol: '€');
  bool _isLoading = false;
  bool _datosConfirmados = false;

  // --- Theme Colors matching the image ---
  final Color _primaryGreen = const Color(0xFF6B8268);
  final Color _textColor = const Color(0xFF333333);
  final Color _borderColor = const Color(0xFFE0E0E0);

  // --- Controllers: Datos del Cliente ---
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _ciudadController = TextEditingController();
  final TextEditingController _observacionesController =
      TextEditingController();
  final TextEditingController _m2Controller = TextEditingController();

  List<String> _estanciasList = ["Cargando..."];
  String _selectedEstancia = "Cargando...";
  String _selectedConcepto = "Selecciona un trabajo...";
  List<String> _conceptosList = ["Selecciona un trabajo..."];

  Map<String, List<Map<String, dynamic>>> _conceptosMap = {};

  @override
  void initState() {
    super.initState();
    _cargarConceptos();
  }

  Future<void> _cargarConceptos() async {
    final data = await ApiService.obtenerConceptos();
    if (data.isNotEmpty) {
      Map<String, List<Map<String, dynamic>>> tempMap = {};
      for (var item in data) {
        String cat = item['categoria'];
        if (!tempMap.containsKey(cat)) {
          tempMap[cat] = [];
        }
        tempMap[cat]!.add(item);
      }
      
      if (mounted) {
        setState(() {
          _conceptosMap = tempMap;
          _estanciasList = tempMap.keys.toList();
          _selectedEstancia = _estanciasList.first;
          _actualizarConceptosList();
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _estanciasList = ["Sin categorías"];
          _selectedEstancia = "Sin categorías";
        });
      }
    }
  }

  void _actualizarConceptosList() {
    _conceptosList = ["Selecciona un trabajo..."];
    if (_conceptosMap.containsKey(_selectedEstancia)) {
      for (var item in _conceptosMap[_selectedEstancia]!) {
        _conceptosList.add(item['descripcion']);
      }
    }
    _selectedConcepto = _conceptosList.first;
  }

  final TextEditingController _cantidadController = TextEditingController(
    text: "1",
  );

  final List<_ConceptoAgregado> _conceptos = [];

  double get _subtotal =>
      _conceptos.fold(0.0, (sum, item) => sum + item.subtotal);
  double get _iva => _subtotal * 0.21;
  double get _total => _subtotal + _iva;

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    _direccionController.dispose();
    _ciudadController.dispose();
    _observacionesController.dispose();
    _cantidadController.dispose();
    _m2Controller.dispose();
    super.dispose();
  }

  void _addConcepto() {
    if (_selectedConcepto == "Selecciona un trabajo...") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un trabajo específico.')),
      );
      return;
    }

    double cantidad =
        double.tryParse(_cantidadController.text.replaceAll(',', '.')) ?? 1.0;
    
    double precio = 0.0;
    if (_conceptosMap.containsKey(_selectedEstancia)) {
      try {
        final found = _conceptosMap[_selectedEstancia]!.firstWhere((e) => e['descripcion'] == _selectedConcepto);
        if (found['precio_base'] != null) {
          precio = (found['precio_base'] as num).toDouble();
        }
      } catch (e) {
        // Not found, default to 0
      }
    }

    setState(() {
      _conceptos.add(
        _ConceptoAgregado(
          concepto: _selectedConcepto,
          cantidad: cantidad,
          precioUnitario: precio,
        ),
      );
      _selectedConcepto = "Selecciona un trabajo...";
      _cantidadController.text = "1";
    });
  }

  void _enviarPresupuesto() async {
    if (_formKey.currentState!.validate()) {
      if (_conceptos.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Añade al menos un concepto al presupuesto.'),
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      final datos = {
        "nombre_cliente": _nombreController.text,
        "email": _emailController.text,
        "telefono": _telefonoController.text,
        "direccion": _direccionController.text,
        "localidad": _ciudadController.text,
        "observaciones":
            _observacionesController.text +
            (_m2Controller.text.isNotEmpty
                ? "\nMetros cuadrados: ${_m2Controller.text} m²"
                : ""),
        "total": _total,
        "detalles": _conceptos
            .map(
              (c) => {
                "concepto": c.concepto,
                "cantidad": c.cantidad,
                "precio_unitario": c.precioUnitario,
              },
            )
            .toList(),
      };

      final exito = await ApiService.crearPresupuesto(datos);

      setState(() => _isLoading = false);

      if (exito) {
        await _descargarPDF();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Presupuesto enviado exitosamente. Generando documento...')),
        );
        _nombreController.clear();
        _telefonoController.clear();
        _emailController.clear();
        _direccionController.clear();
        _ciudadController.clear();
        _observacionesController.clear();
        setState(() {
          _conceptos.clear();
          _datosConfirmados = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al solicitar el presupuesto.')),
        );
      }
    }
  }

  Future<void> _descargarPDF() async {
    final pdf = pw.Document();
    final String fecha = DateFormat('d/M/yyyy').format(DateTime.now());

    // Load the logo image
    pw.MemoryImage? logoImage;
    try {
      final ByteData data = await rootBundle.load('assets/logo.png');
      logoImage = pw.MemoryImage(data.buffer.asUint8List());
    } catch (e) {
      debugPrint("Error cargando logo.png: $e");
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // HEADER
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    if (logoImage != null)
                      pw.Image(logoImage, width: 80)
                    else
                      // Fallback if logo not found
                      pw.Container(
                        width: 50,
                        height: 50,
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColors.grey300),
                          borderRadius: pw.BorderRadius.circular(8),
                        ),
                        child: pw.Center(
                          child: pw.Text("REFORMAS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8)),
                        ),
                      ),
                    pw.SizedBox(width: 16),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("ProReformasVLC", style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex("#2C3E50"))),
                        pw.SizedBox(height: 4),
                        pw.Text("Presupuesto orientativo", style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey600)),
                      ],
                    ),
                  ],
                ),
                pw.Text("Fecha: $fecha", style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(color: PdfColors.grey400, thickness: 1),
            pw.SizedBox(height: 20),

            // REFORMA TITLE
            pw.Text("REFORMA DE ${_selectedEstancia.toUpperCase()} DE ${_m2Controller.text.isNotEmpty ? _m2Controller.text : '0'} M2", style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
            pw.SizedBox(height: 20),

            // DATOS DEL CLIENTE
            pw.Text("DATOS DEL CLIENTE", style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
            pw.SizedBox(height: 10),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Nombre: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), pw.TextSpan(text: _nombreController.text)])),
                      pw.SizedBox(height: 8),
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Email: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), pw.TextSpan(text: _emailController.text)])),
                      pw.SizedBox(height: 8),
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Direccion: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), pw.TextSpan(text: _direccionController.text)])),
                      pw.SizedBox(height: 8),
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Observaciones: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), pw.TextSpan(text: _observacionesController.text.isEmpty ? "-" : _observacionesController.text)])),
                    ],
                  ),
                ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Telefono: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), pw.TextSpan(text: _telefonoController.text)])),
                      pw.SizedBox(height: 8),
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Ciudad: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), pw.TextSpan(text: _ciudadController.text)])),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 30),

            // CONCEPTOS INCLUIDOS
            pw.Text("CONCEPTOS INCLUIDOS", style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              context: context,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex("#2C3E50")),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.white),
              cellAlignment: pw.Alignment.centerLeft,
              cellStyle: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800),
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
              headers: ['Concepto', 'Cantidad', 'Precio unitario', 'Subtotal'],
              data: _conceptos.map((e) => [
                e.concepto,
                e.cantidad.toString(),
                "${formatCurrency.format(e.precioUnitario).replaceAll('€', '').trim()} EUR",
                "${formatCurrency.format(e.subtotal).replaceAll('€', '').trim()} EUR"
              ]).toList(),
            ),
            pw.SizedBox(height: 20),

            // TOTAL SECTION
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.white), // Invisible border for the container
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Row(
                    children: [
                      if (logoImage != null)
                        pw.Image(logoImage, width: 30)
                      else
                        pw.Container(
                          width: 24, height: 24,
                          decoration: const pw.BoxDecoration(color: PdfColors.green, shape: pw.BoxShape.circle),
                        ),
                      pw.SizedBox(width: 10),
                      pw.Text("PRO REFORMAS VALENCIA", style: pw.TextStyle(color: PdfColors.green800, fontWeight: pw.FontWeight.bold, fontStyle: pw.FontStyle.italic)),
                    ]
                  ),
                  pw.Row(
                    children: [
                      pw.Text("Total estimado: ", style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                      pw.Text("${formatCurrency.format(_total).replaceAll('€', '').trim()} EUR", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ];
        },
        footer: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Divider(color: PdfColors.grey400, thickness: 1),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("ProReformasVLC", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                      pw.Text("Reformas y rehabilitacion de vivienda", style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Direccion: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)), pw.TextSpan(text: "C/ Torrente n18, 46014 Valencia, Espana", style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600))])),
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Telefono: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)), pw.TextSpan(text: "+34 606 939 035", style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600))])),
                      pw.RichText(text: pw.TextSpan(children: [pw.TextSpan(text: "Email: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)), pw.TextSpan(text: "julian.proreformasvlc@gmail.com", style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600))])),
                    ],
                  ),
                ],
              ),
            ]
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Presupuesto_${_nombreController.text.replaceAll(' ', '_')}.pdf',
    );
  }

  void _confirmarDatos() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _datosConfirmados = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Datos personales confirmados.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F4), // Light background
      appBar: const CustomAppBar(backgroundColor: Color(0xFF1B4332)),
      drawer: const CustomDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const PageHeader(
              title: "SOLICITA TU PRESUPUESTO",
              subtitle: "Detalla lo que necesitas y te daremos una estimación rápida sin compromiso.",
              imageUrl: "https://images.unsplash.com/photo-1584622650111-993a426fbf0a",
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              if (Navigator.canPop(context)) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: _primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back,
                            color: _primaryGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Volver",
                            style: TextStyle(
                              color: _primaryGreen,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildSection1(isDesktop),
                          const SizedBox(height: 24),
                          _buildSection2(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(flex: 1, child: _buildSection3(isDesktop)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildSection1(isDesktop),
                    const SizedBox(height: 24),
                    _buildSection2(),
                    const SizedBox(height: 24),
                    _buildSection3(isDesktop),
                  ],
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    ],
  ),
),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: _primaryGreen,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTextFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: validator,
      cursorColor: _primaryGreen,
      style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: _borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: _primaryGreen),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF666666)),
          style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
          items: items.map((e) {
            return DropdownMenuItem<T>(value: e, child: Text(e.toString()));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSection1(bool isDesktop) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("1. DATOS DEL CLIENTE"),

          _buildTextFieldLabel("Nombre Completo"),
          _buildTextField(
            controller: _nombreController,
            hint: "Ej. Juan Pérez",
            validator: (value) =>
                value == null || value.isEmpty ? 'Requerido' : null,
          ),
          const SizedBox(height: 16),

          if (isDesktop)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextFieldLabel("Teléfono"),
                      _buildTextField(
                        controller: _telefonoController,
                        hint: "+34 600...",
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Requerido';
                          if (value.length < 9) return 'Mínimo 9 dígitos';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextFieldLabel("Correo Electrónico"),
                      _buildTextField(
                        controller: _emailController,
                        hint: "correo@ejemplo.com",
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Requerido';
                          final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegExp.hasMatch(value)) return 'Correo inválido';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextFieldLabel("Teléfono"),
                _buildTextField(
                  controller: _telefonoController,
                  hint: "+34 600...",
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Requerido';
                    if (value.length < 9) return 'Mínimo 9 dígitos';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFieldLabel("Correo Electrónico"),
                _buildTextField(
                  controller: _emailController,
                  hint: "correo@ejemplo.com",
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Requerido';
                    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegExp.hasMatch(value)) return 'Correo inválido';
                    return null;
                  },
                ),
              ],
            ),
          const SizedBox(height: 16),

          if (isDesktop)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextFieldLabel("Dirección del Proyecto"),
                      _buildTextField(
                        controller: _direccionController,
                        hint: "Calle, número, piso...",
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Requerido' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextFieldLabel("Ciudad"),
                      _buildTextField(
                        controller: _ciudadController,
                        hint: "Ej. Valencia",
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Requerido' : null,
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextFieldLabel("Dirección del Proyecto"),
                _buildTextField(
                  controller: _direccionController,
                  hint: "Calle, número, piso...",
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Requerido' : null,
                ),
                const SizedBox(height: 16),
                _buildTextFieldLabel("Ciudad"),
                _buildTextField(
                  controller: _ciudadController,
                  hint: "Ej. Valencia",
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Requerido' : null,
                ),
              ],
            ),
          const SizedBox(height: 16),

          _buildTextFieldLabel("Observaciones Generales"),
          _buildTextField(
            controller: _observacionesController,
            hint: "Detalles extra sobre la reforma...",
            maxLines: 4,
          ),

          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _confirmarDatos,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text(
                  "CONFIRMAR DATOS PERSONALES",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                _datosConfirmados
                    ? "Datos confirmados ✓"
                    : "Datos pendientes de confirmar",
                style: TextStyle(
                  fontSize: 12,
                  color: _datosConfirmados
                      ? _primaryGreen
                      : const Color(0xFF666666),
                  fontStyle: _datosConfirmados
                      ? FontStyle.normal
                      : FontStyle.normal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection2() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("2. AÑADIR CONCEPTOS"),

          if (!_datosConfirmados)
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9E6), // light yellow
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: const Text(
                "Esta sección está bloqueada. Completa y confirma primero tus datos personales.",
                style: TextStyle(
                  color: Color(0xFFC08343), // dark orange/brown
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          IgnorePointer(
            ignoring: !_datosConfirmados,
            child: Opacity(
              opacity: _datosConfirmados ? 1.0 : 0.5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextFieldLabel("Categoría de Reforma"),
                  _buildDropdown<String>(
                    value: _selectedEstancia,
                    items: _estanciasList,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedEstancia = val;
                          _actualizarConceptosList();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildTextFieldLabel("Trabajo Específico"),
                  _buildDropdown<String>(
                    value: _selectedConcepto,
                    items: _conceptosList,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedConcepto = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextFieldLabel("Cantidad"),
                            _buildTextField(
                              controller: _cantidadController,
                              hint: "1",
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextFieldLabel("Tamaño del habitáculo (m2)"),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _m2Controller,
                                    hint: "Ej. 150",
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      // Logica de 'Listo'
                                      FocusScope.of(context).unfocus();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFD3DDD5),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    child: const Text(
                                      "Listo",
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _addConcepto,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA6B5A6), // Lighter green for adding
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        "+ AÑADIR AL PRESUPUESTO",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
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

  Widget _buildSection3(bool isDesktop) {
    final formatCurrency = NumberFormat.currency(
      locale: 'es_ES',
      symbol: 'EUR',
    );

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("PRESUPUESTO ESTIMADO"),
          Text(
            DateFormat('d/M/yyyy').format(DateTime.now()),
            style: const TextStyle(color: Color(0xFF888888), fontSize: 12),
          ),
          const SizedBox(height: 24),

          // Table header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                "Concepto",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              Text(
                "Subtotal",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(height: 1, color: Color(0xFFE0E0E0)),
          ),

          // Items
          if (_conceptos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40.0),
              child: Center(
                child: Text(
                  "Aún no has añadido conceptos a tu\npresupuesto.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF888888), fontSize: 13),
                ),
              ),
            )
          else
            ..._conceptos.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "${item.cantidad}x ${item.concepto}",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF555555),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatCurrency.format(item.subtotal),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF555555),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(height: 1, color: Color(0xFFE0E0E0)),
          ),

          // Totals text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Subtotal:",
                style: TextStyle(color: Color(0xFF555555), fontSize: 13),
              ),
              Text(
                formatCurrency.format(_subtotal),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "IVA (21%):",
                style: TextStyle(color: Color(0xFF555555), fontSize: 13),
              ),
              Text(
                formatCurrency.format(_iva),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Big Green Box (Desktop) or Text Row (Mobile)
          if (isDesktop)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: _primaryGreen,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                children: [
                  const Text(
                    "TOTAL ESTIMADO",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatCurrency.format(_total),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "TOTAL ESTIMADO",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: _primaryGreen,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    formatCurrency.format(_total),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Información Orientativa
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF9E6),
                border: Border(
                  left: BorderSide(color: Color(0xFFC58640), width: 4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "INFORMACIÓN ORIENTATIVA",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFFA66615),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Este documento tiene carácter meramente informativo y se basa en precios medios de mercado para materiales y mano de obra. El importe final puede variar según mediciones definitivas, calidades elegidas y condiciones reales de ejecución en obra.",
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF555555),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Download Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _enviarPresupuesto,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "VER PRESUPUESTO",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
