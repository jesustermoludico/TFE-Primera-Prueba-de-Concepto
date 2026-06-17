import 'package:flutter/material.dart';
import 'package:thinkeducation/pages/SdA/curricular_manager_singleton.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/services/api_chat_gpt_library.dart';

class CurricularPanel extends StatefulWidget {
  const CurricularPanel({super.key});

  @override
  State<CurricularPanel> createState() => _CurricularPanelState();
}

class _CurricularPanelState extends State<CurricularPanel> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CurricularManager(),
      builder: (context, child) {
        return _buildGrid(context);
      },
    );
  }

  Widget _buildGrid(BuildContext context) {
    final buttons = [
      {'icon': Icons.school_outlined, 'label': 'Orientaciones', 'cat': 'orientaciones'},
      {'icon': Icons.trending_up, 'label': 'Prospectiva', 'cat': 'prospectiva'},
      {'icon': Icons.assignment, 'label': 'RA/CE', 'cat': 'ra_ce'},
      {'icon': Icons.library_books, 'label': 'Contenidos', 'cat': 'contenidos'},
      {'icon': Icons.flag, 'label': 'ObG', 'cat': 'objetivos'},
      {'icon': Icons.psychology, 'label': 'CPPs', 'cat': 'competencias'},
      {'icon': Icons.lightbulb, 'label': 'Metodologías', 'cat': 'metodologias'},
      {'icon': Icons.emoji_emotions, 'label': 'Skills', 'cat': 'softskills'},
      {'icon': Icons.public, 'label': 'ODs', 'cat': 'ods'},
      {'icon': Icons.rocket_launch, 'label': 'XXI', 'cat': 'retos'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 1.6,
        crossAxisSpacing: AppTheme.spacingM,
        mainAxisSpacing: AppTheme.spacingS,
      ),
      itemCount: buttons.length,
      itemBuilder: (context, index) {
        final btn = buttons[index];
        final category = btn['cat'] as String;
        final manager = CurricularManager();
        
        final bool hasSelections = manager.hasSelections(category);
        final Color accentColor = hasSelections ? AppTheme.successColor : Colors.grey;

        return _buildButton(context, btn['icon'] as IconData, btn['label'] as String, category, accentColor);
      },
    );
  }

  Widget _buildButton(BuildContext context, IconData icon, String label, String category, Color accentColor) {
    final theme = Theme.of(context);
    final manager = CurricularManager();
    final isIncluded = manager.includeInVincular[category] ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showDialog(context, category, label),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor, width: 2),
              boxShadow: [
                BoxShadow(color: accentColor.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: accentColor),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: accentColor, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => manager.toggleIncludeInVincular(category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isIncluded ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isIncluded ? Colors.green : Colors.grey),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(isIncluded ? Icons.link : Icons.link_off, size: 10, color: isIncluded ? Colors.green : Colors.grey),
                        const SizedBox(width: 2),
                        Text(isIncluded ? 'ON' : 'OFF', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isIncluded ? Colors.green : Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDialog(BuildContext context, String category, String title) {
    if (CurricularManager().moduleData == null) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: MediaQuery.of(ctx).size.width * 0.9,
          height: MediaQuery.of(ctx).size.height * 0.8,
          constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusM)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(title, style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        // Ejecutar lógica de ChatGPT cuando se cierra el popup de RA/CE
                        if (category == 'ra_ce') {
                          _procesarSeleccionRAce();
                        }
                      },
                      icon: const Icon(Icons.close)
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  child: ListenableBuilder(
                    listenable: CurricularManager(),
                    builder: (context, _) => _buildContent(category),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      // También ejecutar la lógica cuando se cierra el diálogo por cualquier medio
      if (category == 'ra_ce') {
        _procesarSeleccionRAce();
      }
    });
  }

  Widget _buildContent(String category) {
    final manager = CurricularManager();
    final data = manager.moduleData!;

    switch (category) {
      // -----------------------------------------------------------
      // 1. ORIENTACIONES
      // -----------------------------------------------------------
      case 'orientaciones':
        final txt = data['orientaciones_pedagogicas'] as String?;
        if (txt == null || txt.isEmpty) return const Center(child: Text('Sin información disponible'));
        return CheckboxListTile(
          title: Text(txt),
          value: manager.selectedOrientaciones['orientaciones'] ?? false,
          onChanged: (v) => manager.toggleSelection(manager.selectedOrientaciones, 'orientaciones', v!),
        );

      // -----------------------------------------------------------
      // 2. PROSPECTIVA
      // -----------------------------------------------------------
      case 'prospectiva':
        final info = data['informacion_ciclo'];
        final txt = info != null ? info['cf_prospectiva_descripcion'] as String? : null;
        if (txt == null || txt.isEmpty) return const Center(child: Text('Sin información disponible'));
        return CheckboxListTile(
          title: Text(txt),
          value: manager.selectedProspectiva['prospectiva'] ?? false,
          onChanged: (v) => manager.toggleSelection(manager.selectedProspectiva, 'prospectiva', v!),
        );

      // -----------------------------------------------------------
      // 3. RA / CE
      // -----------------------------------------------------------
      case 'ra_ce':
        final raList = data['grupo_ra_con_sus_ce'] as List? ?? [];
        if (raList.isEmpty) return const Center(child: Text('No hay RA/CE disponibles'));
        
        return ListView.builder(
          itemCount: raList.length,
          itemBuilder: (context, index) {
            final ra = raList[index];
            final raId = ra['id_ra'].toString();
            final ceList = ra['criterios_evaluacion'] as List? ?? [];
            
            return ExpansionTile(
              title: CheckboxListTile(
                title: Text(ra['ra_descripcion'] ?? ''),
                value: manager.selectedRA[raId] ?? false,
                onChanged: (v) => manager.toggleRA(raId, v!),
              ),
              children: ceList.map<Widget>((ce) {
                final ceId = ce['id_ce'].toString();
                return Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: CheckboxListTile(
                    title: Text(ce['ce_descripcion'] ?? ''),
                    value: manager.selectedCE[ceId] ?? false,
                    onChanged: (v) => manager.toggleSelection(manager.selectedCE, ceId, v!),
                  ),
                );
              }).toList(),
            );
          },
        );

      // -----------------------------------------------------------
      // 4. CONTENIDOS (Bloques -> Elementos)
      // -----------------------------------------------------------
      case 'contenidos':
        final bloques = data['bloques_contenidos'] as List? ?? [];
        if (bloques.isEmpty) return const Center(child: Text('No hay bloques de contenido'));

        return ListView.builder(
          itemCount: bloques.length,
          itemBuilder: (context, index) {
            final bloque = bloques[index];
            final bloqueId = bloque['id_bloque'].toString();
            final elementos = bloque['elementos_bloque'] as List? ?? [];

            return ExpansionTile(
              title: CheckboxListTile(
                title: Text(bloque['contenido_titulo'] ?? ''),
                value: manager.selectedBloques[bloqueId] ?? false,
                onChanged: (v) => manager.toggleBloque(bloqueId, v!),
              ),
              children: elementos.map<Widget>((el) {
                final elId = el['id_elemento'].toString();
                return Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: CheckboxListTile(
                    title: Text(el['elemento_contenidos_descripcion'] ?? ''),
                    value: manager.selectedElementos[elId] ?? false,
                    onChanged: (v) => manager.toggleSelection(manager.selectedElementos, elId, v!),
                  ),
                );
              }).toList(),
            );
          },
        );

      // -----------------------------------------------------------
      // 5. OBJETIVOS (ObG)
      // -----------------------------------------------------------
      case 'objetivos':
        final objetivos = data['objetivos_generales_del_ciclo'] as List? ?? [];
        if (objetivos.isEmpty) return const Center(child: Text('No hay objetivos generales'));

        return ListView.builder(
          itemCount: objetivos.length,
          itemBuilder: (context, index) {
            final ob = objetivos[index];
            final obId = ob['id_objetivo_general'].toString();
            return CheckboxListTile(
              title: Text(ob['og_descripcion'] ?? ''),
              value: manager.selectedObjetivos[obId] ?? false,
              onChanged: (v) => manager.toggleSelection(manager.selectedObjetivos, obId, v!),
            );
          },
        );

      // -----------------------------------------------------------
      // 6. COMPETENCIAS (CPPs)
      // -----------------------------------------------------------
      case 'competencias':
        final cpps = data['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];
        if (cpps.isEmpty) return const Center(child: Text('No hay competencias disponibles'));

        return ListView.builder(
          itemCount: cpps.length,
          itemBuilder: (context, index) {
            final cpp = cpps[index];
            final cppId = cpp['id_competencia'].toString();
            return CheckboxListTile(
              title: Text('${cpp['ccps_letra']}) ${cpp['ccps_descripcion']}'),
              value: manager.selectedCompetencias[cppId] ?? false,
              onChanged: (v) => manager.toggleSelection(manager.selectedCompetencias, cppId, v!),
            );
          },
        );

      // -----------------------------------------------------------
      // 7. METODOLOGÍAS
      // -----------------------------------------------------------
      case 'metodologias':
        final metodos = data['metodologias'] as List? ?? [];
        if (metodos.isEmpty) return const Center(child: Text('No hay metodologías disponibles'));

        return ListView.builder(
          itemCount: metodos.length,
          itemBuilder: (context, index) {
            final m = metodos[index];
            final mId = m['id_metodologia'].toString();
            return CheckboxListTile(
              title: Text(m['metodologia_titulo'] ?? ''),
              subtitle: Text(m['metodologia_descripcion'] ?? ''),
              value: manager.selectedMetodologias[mId] ?? false,
              onChanged: (v) => manager.toggleSelection(manager.selectedMetodologias, mId, v!),
            );
          },
        );

      // -----------------------------------------------------------
      // 8. SOFTSKILLS
      // -----------------------------------------------------------
      case 'softskills':
        final soft = data['softskills'] as List? ?? [];
        if (soft.isEmpty) return const Center(child: Text('No hay softskills disponibles'));

        return ListView.builder(
          itemCount: soft.length,
          itemBuilder: (context, index) {
            final cat = soft[index];
            final items = cat['softskills_items'] as List? ?? [];

            return ExpansionTile(
              title: Text(cat['sk_cat_nombre'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(cat['sk_cat_descripcion'] ?? ''),
              children: items.map<Widget>((item) {
                final itemId = item['id_softskills_items'].toString();
                return CheckboxListTile(
                  title: Text(item['sk_item_titulo'] ?? ''),
                  subtitle: Text(item['sk_item_descripcion'] ?? ''),
                  value: manager.selectedSoftskills[itemId] ?? false,
                  onChanged: (v) => manager.toggleSelection(manager.selectedSoftskills, itemId, v!),
                );
              }).toList(),
            );
          },
        );

      // -----------------------------------------------------------
      // 9. ODS
      // -----------------------------------------------------------
      case 'ods':
        final odsList = data['ods'] as List? ?? [];
        if (odsList.isEmpty) return const Center(child: Text('No hay ODS disponibles'));

        return ListView.builder(
          itemCount: odsList.length,
          itemBuilder: (context, index) {
            final ods = odsList[index];
            final odsId = ods['id_ods'].toString();
            final metas = ods['metas'] as List? ?? [];

            return ExpansionTile(
              title: CheckboxListTile(
                title: Text('${ods['ods_codigo']}. ${ods['ods_titulo']}'),
                value: manager.selectedODS[odsId] ?? false,
                onChanged: (v) => manager.toggleODS(odsId, v!),
              ),
              children: metas.map<Widget>((meta) {
                final metaId = meta['id_meta'].toString();
                return Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: CheckboxListTile(
                    title: Text('Meta ${meta['meta_codigo']}'),
                    subtitle: Text(meta['meta_descripcion'] ?? ''),
                    value: manager.selectedMetas[metaId] ?? false,
                    onChanged: (v) => manager.toggleSelection(manager.selectedMetas, metaId, v!),
                  ),
                );
              }).toList(),
            );
          },
        );

      // -----------------------------------------------------------
      // 10. RETOS (Siglo XXI)
      // -----------------------------------------------------------
      case 'retos':
        final retos = data['retos_siglo_xxi'] as List? ?? [];
        if (retos.isEmpty) return const Center(child: Text('No hay retos disponibles'));

        return ListView.builder(
          itemCount: retos.length,
          itemBuilder: (context, index) {
            final r = retos[index];
            final rId = r['id_reto'].toString();
            return CheckboxListTile(
              title: Text(r['reto_titulo'] ?? ''),
              subtitle: Text(r['reto_descripcion'] ?? ''),
              value: manager.selectedRetos[rId] ?? false,
              onChanged: (v) => manager.toggleSelection(manager.selectedRetos, rId, v!),
            );
          },
        );

      // -----------------------------------------------------------
      // DEFAULT
      // -----------------------------------------------------------
      default:
        return Center(child: Text('Categoría no implementada: $category'));
    }
  }

  // Método para procesar la selección de RA/CE y obtener elementos relacionados de ChatGPT
  Future<void> _procesarSeleccionRAce() async {
    final manager = CurricularManager();

    try {
      // Verificar si hay RA/CE seleccionados
      final elementosSeleccionados = manager.obtenerElementosSeleccionados();
      if (elementosSeleccionados.isEmpty || !elementosSeleccionados.containsKey('ra_ce')) {
        return; // No hay RA/CE seleccionados, no hacer nada
      }

      // Obtener todos los elementos disponibles
      final todosLosElementos = manager.obtenerTodosLosElementos();
      if (todosLosElementos.isEmpty) {
        return; // No hay elementos disponibles
      }

      // Mostrar mensaje de carga al usuario
      _mostrarMensajeCargaIA();

      // Crear instancia del servicio ChatGPT
      final chatGPTService = ChatGPTService();

      // Llamar a ChatGPT para obtener elementos relacionados
      final relacionesResponse = await chatGPTService.relacionarElementosCurriculares(
        raceSeleccionados: elementosSeleccionados,
        todosLosElementos: todosLosElementos,
      );

      // Aplicar las selecciones automáticas
      manager.aplicarSeleccionesAutomaticas(relacionesResponse);

      // Mostrar mensaje de éxito
      _mostrarMensajeExito();

    } catch (e) {
      // Mostrar mensaje de error al usuario
      _mostrarMensajeError();
      debugPrint('Error procesando selección RA/CE: $e');
    }
  }

  // Método para mostrar mensaje de carga
  void _mostrarMensajeCargaIA() {
    // Intentar obtener el contexto desde el BuildContext actual
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Conectando elementos curriculares con IA...',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.primaryColor,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Método para mostrar mensaje de éxito
  void _mostrarMensajeExito() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Elementos curriculares conectados exitosamente',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Método para mostrar mensaje de error
  void _mostrarMensajeError() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Error al conectar elementos. Inténtalo de nuevo.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}