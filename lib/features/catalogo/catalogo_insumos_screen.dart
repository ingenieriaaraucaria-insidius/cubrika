import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_formatter.dart';

class CatalogoInsumosScreen extends ConsumerStatefulWidget {
  const CatalogoInsumosScreen({super.key});

  @override
  ConsumerState<CatalogoInsumosScreen> createState() =>
      _CatalogoInsumosScreenState();
}

class _CatalogoInsumosScreenState extends ConsumerState<CatalogoInsumosScreen> {
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final insumosAsync = ref.watch(insumosMaestroProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo Maestro de Precios'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar insumo (ej. PVC, EVA, Maestro)...',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _busqueda = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: insumosAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (insumos) {
                final filtrados = insumos.where((i) {
                  if (_busqueda.isEmpty) return true;
                  return i.nombre.toLowerCase().contains(_busqueda) ||
                      i.codigo.toLowerCase().contains(_busqueda) ||
                      i.tipo.toLowerCase().contains(_busqueda);
                }).toList();

                return ListView.separated(
                  itemCount: filtrados.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = filtrados[index];
                    final esMo = item.tipo == 'MANO_OBRA';
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: esMo
                            ? Colors.indigo.shade100
                            : Colors.amber.shade100,
                        child: Icon(
                          esMo ? Icons.engineering : Icons.inventory_2,
                          color: esMo
                              ? Colors.indigo.shade900
                              : Colors.amber.shade900,
                        ),
                      ),
                      title: Text(item.nombre),
                      subtitle: Text('${item.codigo} · Unidad: ${item.unidad}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatoClp(item.precioNeto),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const Text(
                            'Neto · Editar',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                      onTap: () => _editarPrecio(item),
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

  Future<void> _editarPrecio(Insumo insumo) async {
    final ctrl = TextEditingController(text: insumo.precioNeto.toString());
    final nuevoPrecio = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(insumo.nombre),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unidad: ${insumo.unidad}. Este cambio aplica a partidas nuevas (no altera obras antiguas).',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Precio Neto CLP',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text.replaceAll('.', '').trim());
              if (val != null && val >= 0) Navigator.pop(ctx, val);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (nuevoPrecio != null) {
      await ref
          .read(dbProvider)
          .actualizarPrecioInsumo(insumo.id, nuevoPrecio);
    }
  }
}