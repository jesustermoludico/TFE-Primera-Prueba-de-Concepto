import 'package:flutter/material.dart';
import 'package:thinkeducation/pages/main/account_singleton.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/pages/SdA/sda_info_page.dart';
import 'package:thinkeducation/pages/SdA/sda_page.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/models/sda_modulo_docente_response.dart';

class SdAListsPage extends StatefulWidget {
  final String moduleId;
  final String cycleId;
  final Map<String, dynamic> moduleData;
  final Map<String, dynamic> cycleData;

  const SdAListsPage({super.key, required this.moduleId, required this.cycleId, required this.moduleData, required this.cycleData});

  @override
  State<SdAListsPage> createState() => _SdAListsPageState();
}

class _SdAListsPageState extends State<SdAListsPage> {
  final ApiService _apiService = ApiService();
  final AccountSingleton _account = AccountSingleton();
  bool _isDeleting = false;

  SdAData? _selectedSdA;
  List<SdAData> _sdas = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadSdAsList();
  }

  Future<void> _loadSdAsList() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Verificar que tengamos ID de docente
      if (_account.idDocente == null || _account.idDocente!.isEmpty) {
        throw Exception('ID de docente no disponible');
      }

      // Crear endpoint usando la clase ApiEndpoints
      final endpoint = ApiEndpoints.replacePathParams(ApiEndpoints.situationsByModuleAndTeacher, {'id_module': widget.moduleId, 'id_docente': _account.idDocente!});

      final request = ApiRequest(endpoint: endpoint);

      final response = await _apiService.get(request);

      if (response.isSuccess && response.data != null) {
        final sdaResponse = SdAModuloDocenteResponse.fromJson(response.data as Map<String, dynamic>);

        setState(() {
          _sdas = sdaResponse.data;
          _isLoading = false;
        });
      } else {
        throw Exception(response.message ?? 'Respuesta inválida del servidor');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
        _sdas = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(title: Text('SdAs - ${widget.moduleData['title'] ?? 'Módulo'}'), centerTitle: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _buildErrorView(theme)
          : isLargeScreen
          ? _buildSplitView(theme)
          : _buildMobileView(theme),
    );
  }

  Widget _buildErrorView(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
          const SizedBox(height: AppTheme.spacingM),
          Text('Error al cargar las SdAs', style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.error)),
          const SizedBox(height: AppTheme.spacingS),
          Text(_error ?? '', style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppTheme.spacingM),
          ElevatedButton(onPressed: _loadSdAsList, child: const Text('Reintentar')),
        ],
      ),
    );
  }

  Widget _buildSplitView(ThemeData theme) {
    return Row(
      children: [
        // Panel izquierdo - lista SdAs
        Expanded(flex: 2, child: _buildSdAsList(theme)),

        // Divisor
        Container(width: 1, color: theme.dividerColor),

        // Panel derecho - detalle SdA
        Expanded(
          flex: 3,
          child: _selectedSdA == null ? _buildEmptyDetails(theme) : SdAInfoPage(sdaData: _selectedSdA!.toJson(), moduleData: widget.moduleData, cycleData: widget.cycleData),
        ),
      ],
    );
  }

  Widget _buildMobileView(ThemeData theme) {
    return _selectedSdA == null ? _buildSdAsList(theme) : SdAInfoPage(sdaData: _selectedSdA!.toJson(), moduleData: widget.moduleData, cycleData: widget.cycleData);
  }

  Widget _buildSdAsList(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusM)),
            child: Row(
              children: [
                Icon(Icons.school, color: AppTheme.primaryColor, size: 32),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Situaciones de Aprendizaje',
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                      ),
                      Text(widget.moduleData['title'] ?? 'Módulo', style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.primaryColor.withOpacity(0.8))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Barra de búsqueda (de momento solo UI)
          TextField(
            decoration: InputDecoration(
              hintText: 'Buscar SdAs...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusM)),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Lista de SdAs
          Expanded(
            child: ListView.builder(
              itemCount: _sdas.length,
              itemBuilder: (context, index) {
                final sda = _sdas[index];
                final isSelected = _selectedSdA?.idSda == sda.idSda;

                return _buildSdACard(theme, sda, isSelected);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSdACard(ThemeData theme, SdAData sda, bool isSelected) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      elevation: isSelected ? 4 : 2,
      color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : null,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedSdA = sda;
          });
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fila superior: número, temporalización y botón borrar
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: AppTheme.spacingXS),
                    decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(AppTheme.radiusS)),
                    child: Text(
                      'SdA ${sda.numeroDisplay} - ${sda.idSda}',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: AppTheme.spacingXS),
                    decoration: BoxDecoration(color: AppTheme.accentColor.withOpacity(0.2), borderRadius: BorderRadius.circular(AppTheme.radiusS)),
                    child: Text(
                      sda.sdaTemporalizacion ?? 'Sin temporalización',
                      style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.accentColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  // Botón editar SdA
                  IconButton(icon: const Icon(Icons.edit_outlined), padding: EdgeInsets.zero, constraints: const BoxConstraints(), color: Colors.blue.shade400, tooltip: 'Editar SdA', onPressed: () => _editSdA(sda)),
                  const SizedBox(width: AppTheme.spacingXS),
                  // Botón eliminar SdA
                  IconButton(icon: const Icon(Icons.delete_outline), padding: EdgeInsets.zero, constraints: const BoxConstraints(), color: Colors.red.shade400, tooltip: 'Eliminar SdA', onPressed: () => _confirmAndDeleteSdA(sda)),
                ],
              ),
              const SizedBox(height: AppTheme.spacingS),

              // Título
              Text(
                sda.tituloDisplay,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: isSelected ? AppTheme.primaryColor : null),
              ),
              const SizedBox(height: AppTheme.spacingS),

              // Descripción resumida
              Text(
                sda.descripcionResumen,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppTheme.spacingS),

              // Fila de información adicional
              Row(children: [const Spacer(), if (sda.estaCompleta) _buildStatChip(theme, Icons.check_circle, 'Completa', Colors.green) else _buildStatChip(theme, Icons.pending, 'Pendiente', Colors.orange)]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndDeleteSdA(SdAData sda) async {
    // 1ª confirmación: aviso general
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar SdA'),
        content: Text(
          'Vas a eliminar la SdA "${sda.tituloDisplay}".\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Continuar')),
        ],
      ),
    );

    if (firstConfirm != true) return;

    // 2ª confirmación: detalle de lo que implica
    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmación final'),
        content: const Text(
          'Se eliminarán la SdA, sus sesiones, actividades y evaluaciones '
          'asociadas según las reglas de la base de datos.\n\n'
          '¿Seguro que quieres continuar?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('No, volver')),
          FilledButton.tonal(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sí, eliminar')),
        ],
      ),
    );

    if (secondConfirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      final api = ApiService();

      // Ajusta cómo obtienes el idDocente en tu app
      final int idDocente = _account.idDocente != null ? int.parse(_account.idDocente!) : throw Exception('ID de docente no disponible');

      final request = ApiRequest(endpoint: ApiEndpoints.sdaDelete, pathParams: {'id_modulo': widget.moduleId.toString(), 'id_docente': idDocente.toString(), 'id_sda': sda.idSda.toString()});

      final response = await api.delete<Map<String, dynamic>>(request);

      if (!response.isSuccess) {
        // Manejo de error de API
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se ha podido eliminar la SdA: ${response.message ?? 'Error desconocido'}')));
        }
        return;
      }

      // Aquí refrescas la lista o eliminas la SdA localmente
      // Ejemplo genérico:
      // setState(() {
      //   _sdas.removeWhere((item) => item.idSda == sda.idSda);
      //   if (_selectedSdA?.idSda == sda.idSda) {
      //     _selectedSdA = null;
      //   }
      // });

      if (mounted) {
        await _loadSdAsList();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SdA eliminada correctamente')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al eliminar la SdA: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  void _editSdA(SdAData sda) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SdAPage(
          moduleId: widget.moduleId,
          cycleId: widget.cycleId,
          idSda: sda.idSda.toString()
        ),
      ),
    );
  }

  Widget _buildStatChip(ThemeData theme, IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: AppTheme.spacingXS),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusS)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyDetails(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingXL),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school_outlined, size: 64, color: theme.disabledColor),
            const SizedBox(height: AppTheme.spacingL),
            Text('Selecciona una SdA', style: theme.textTheme.headlineSmall?.copyWith(color: theme.disabledColor)),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              'Elige una Situación de Aprendizaje de la lista para ver sus detalles',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.disabledColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
