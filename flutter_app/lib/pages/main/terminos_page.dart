import 'package:flutter/material.dart';

class TerminosPage extends StatelessWidget {
  const TerminosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Términos y Condiciones'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor.withValues(alpha: 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Icon(
                      Icons.description_rounded,
                      size: 64,
                      color: theme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Términos y Condiciones de Uso',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  _buildSection(
                    theme,
                    '1. Aceptación de los Términos',
                    'Al acceder y utilizar la aplicación ThinkEducation, usted acepta estar legalmente vinculado por estos términos y condiciones de uso. Si no está de acuerdo con alguno de estos términos, no utilice esta aplicación.',
                  ),

                  _buildSection(
                    theme,
                    '2. Uso de la Aplicación',
                    'ThinkEducation es una plataforma educativa diseñada para facilitar la gestión académica. El usuario se compromete a utilizar la aplicación únicamente para fines educativos y de manera responsable.',
                  ),

                  _buildSection(
                    theme,
                    '3. Privacidad y Datos Personales',
                    'Nos comprometemos a proteger su privacidad. Los datos personales recopilados se utilizarán exclusivamente para proporcionar los servicios educativos y mejorar la experiencia del usuario. No compartiremos su información personal con terceros sin su consentimiento.',
                  ),

                  _buildSection(
                    theme,
                    '4. Responsabilidades del Usuario',
                    'El usuario es responsable de mantener la confidencialidad de sus credenciales de acceso y de todas las actividades que se realicen bajo su cuenta. Debe notificar inmediatamente cualquier uso no autorizado de su cuenta.',
                  ),

                  _buildSection(
                    theme,
                    '5. Contenido y Propiedad Intelectual',
                    'Todo el contenido educativo, incluyendo textos, imágenes, videos y materiales didácticos, está protegido por derechos de autor. El uso del contenido está limitado a fines educativos personales.',
                  ),

                  _buildSection(
                    theme,
                    '6. Disponibilidad del Servicio',
                    'Nos esforzamos por mantener la aplicación disponible las 24 horas del día, pero no garantizamos que el servicio esté libre de interrupciones. Podemos realizar mantenimientos programados que puedan afectar temporalmente la disponibilidad.',
                  ),

                  _buildSection(
                    theme,
                    '7. Modificaciones',
                    'Nos reservamos el derecho de modificar estos términos y condiciones en cualquier momento. Los cambios se notificarán a través de la aplicación y entrarán en vigor inmediatamente después de su publicación.',
                  ),

                  _buildSection(
                    theme,
                    '8. Contacto',
                    'Si tiene preguntas sobre estos términos y condiciones, puede contactarnos a través de los canales oficiales de la institución educativa.',
                  ),

                  const SizedBox(height: 32),

                  Center(
                    child: Text(
                      'Última actualización: Diciembre 2024',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(ThemeData theme, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}