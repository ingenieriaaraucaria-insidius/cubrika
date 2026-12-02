import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/perfil_emisor.dart';

class PerfilEmisorScreen extends ConsumerStatefulWidget {
  const PerfilEmisorScreen({super.key});

  @override
  ConsumerState<PerfilEmisorScreen> createState() => _PerfilEmisorScreenState();
}

class _PerfilEmisorScreenState extends ConsumerState<PerfilEmisorScreen> {
  late final TextEditingController _empresaCtrl;
  late final TextEditingController _rutCtrl;
  late final TextEditingController _contactoCtrl;
  late final TextEditingController _pagoCtrl;
  late final TextEditingController _plazoCtrl;
  late final TextEditingController _validezCtrl;
  late final TextEditingController _exclusionesCtrl;
  late bool _incluirAnexo;

  @override
  void initState() {
    super.initState();
    final p = ref.read(perfilEmisorProvider);
    _empresaCtrl = TextEditingController(text: p.nombreEmpresa);
    _rutCtrl = TextEditingController(text: p.rutORegistro);
    _contactoCtrl = TextEditingController(text: p.contacto);
    _pagoCtrl = TextEditingController(text: p.formaPagoDefault);
    _plazoCtrl = TextEditingController(text: p.plazoDefault);
    _validezCtrl = TextEditingController(text: p.validezDiasDefault.toString());
    _exclusionesCtrl = TextEditingController(text: p.exclusionesDefault);
    _incluirAnexo = p.incluirAnexoDefault;
  }

  @override
  void dispose() {
    _empresaCtrl.dispose();
    _rutCtrl.dispose();
    _contactoCtrl.dispose();
    _pagoCtrl.dispose();
    _plazoCtrl.dispose();
    _validezCtrl.dispose();
    _exclusionesCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nuevo = PerfilEmisor(
      nombreEmpresa: _empresaCtrl.text.trim(),
      rutORegistro: _rutCtrl.text.trim(),
      contacto: _contactoCtrl.text.trim(),
      formaPagoDefault: _pagoCtrl.text.trim(),
      plazoDefault: _plazoCtrl.text.trim(),
      validezDiasDefault: int.tryParse(_validezCtrl.text.trim()) ?? 15,
      exclusionesDefault: _exclusionesCtrl.text.trim(),
      incluirAnexoDefault: _incluirAnexo,
    );

    await ref.read(perfilEmisorProvider.notifier).guardar(nuevo);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perfil de cotización guardado para futuros PDF.'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil de Cotización'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text(
            'Estos datos se cargan automáticamente cada vez que generas un PDF en terreno.',
            style: TextStyle(fontSize: 12.5, color: Colors.black54),
          ),
          const SizedBox(height: 14),
          const Text(
            'IDENTIFICACIÓN DEL EMISOR',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _empresaCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Empresa o Nombre Profesional',
              hintText: 'Ej: Ingeniería SpA / Nombre Apellido',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _rutCtrl,
            decoration: const InputDecoration(
              labelText: 'RUT / Registro Profesional (opcional)',
              hintText: 'Ej: RUT 77.xxx.xxx-x / Reg. SEC / I.C.I.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _contactoCtrl,
            decoration: const InputDecoration(
              labelText: 'Teléfono / Correo / Ciudad (opcional)',
              hintText: 'Ej: +56 9 xxxx xxxx · contacto@empresa.cl',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'CONDICIONES COMERCIALES POR DEFECTO',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _pagoCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Forma de pago por hitos',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _plazoCtrl,
            decoration: const InputDecoration(
              labelText: 'Plazo de ejecución',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _validezCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Validez de la oferta (días corridos)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _exclusionesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Cláusula de exclusiones',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 6),
          CheckboxListTile(
            value: _incluirAnexo,
            contentPadding: EdgeInsets.zero,
            title: const Text('Incluir anexo de cubicación (NCh 353) por defecto'),
            onChanged: (v) => setState(() => _incluirAnexo = v ?? true),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('GUARDAR PERFIL'),
            ),
          ),
        ],
      ),
    );
  }
}