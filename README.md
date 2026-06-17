# Planificación Estratégica Docente

> **v1.0.0** — Primera versión entregada como parte del Trabajo de Fin de Estudios (TFE) de UNIR.  
> Esta versión corresponde a la prueba de concepto y primera base funcional presentada en el TFE. No representa necesariamente la versión final o más reciente del proyecto en evolución.

**Proyecto desarrollado y evaluado en el Workshop de revisión del Anexo A**

---

## Autor

**Jesús Villarroya Lancis**

Proyecto desarrollado como parte del **Trabajo de Fin de Estudios del Grado en Ingeniería Informática** de la **Universidad Internacional de La Rioja (UNIR)**.

**Título del TFE:**  
*Diseño y prueba de concepto de una aplicación web basada en inteligencia artificial para la planificación docente.*

---

## Descripción general

**Planificación Estratégica Docente (TFE - UNIR)** es una aplicación web progresiva orientada al diseño, desarrollo y estructuración de unidades didácticas y situaciones de aprendizaje dentro del sistema educativo español, especialmente bajo el enfoque competencial de la **LOMLOE**.

La plataforma ha sido diseñada para facilitar la creación, gestión y organización de contenidos curriculares en **Educación Secundaria**, **Bachillerato** y **Formación Profesional**.

La aplicación permite trabajar con elementos curriculares como competencias clave, descriptores operativos, resultados de aprendizaje, criterios de evaluación, saberes básicos, contenidos, metodologías, recursos de evaluación, ODS, retos del siglo XXI y competencias transversales, integrándolos en una estructura coherente para apoyar la planificación docente.

Su objetivo principal es reducir la fragmentación de herramientas y documentos que intervienen en la programación didáctica, ofreciendo un entorno centralizado, flexible y orientado a la toma de decisiones educativas.

La solución no pretende sustituir el criterio profesional del docente, sino actuar como una herramienta de apoyo para organizar, relacionar y dar coherencia a los elementos normativos, pedagógicos y contextuales que intervienen en la planificación educativa.

---

## Alcance de esta versión

Esta versión constituye una **primera prueba de concepto funcional** desarrollada en el marco del TFE.

**Proyecto desarrollado y evaluado en el Workshop de revisión del Anexo A**

El proyecto se centra principalmente en el plano estratégico de la acción docente, es decir, en la planificación previa a la intervención en el aula. Por tanto, esta versión no debe entenderse como un producto comercial cerrado, sino como una base inicial que puede evolucionar hacia una herramienta más amplia de apoyo integral a la acción docente.

Entre sus objetivos principales se encuentran:

- Organizar elementos curriculares y pedagógicos.
- Relacionar resultados de aprendizaje, criterios de evaluación, contenidos, competencias, metodologías y recursos.
- Facilitar el diseño de unidades didácticas y situaciones de aprendizaje.
- Integrar inteligencia artificial generativa como apoyo a la planificación.
- Mantener la supervisión humana y el control docente sobre las propuestas generadas.
- Permitir la exportación de diseños y materiales en formato reutilizable.

---

## Estructura del proyecto

```text
FlutterAPP/
├── flutter_app/              # Aplicación cliente Flutter multiplataforma
├── backend_codeigniter4/     # API REST en PHP con CodeIgniter 4
└── db/                       # Dump de la base de datos MySQL/MariaDB
```

---

## Tecnologías utilizadas

### Frontend — Flutter

| Tecnología | Versión / detalle |
|---|---|
| Flutter / Dart | SDK ^3.9.2 |
| Plataformas previstas | Android, iOS, Web, Windows, Linux y macOS |

**Paquetes principales:**

| Paquete | Función |
|---|---|
| `http` | Comunicación con la API REST |
| `shared_preferences` | Persistencia local de sesión y configuración |
| `pdf` + `printing` | Generación y exportación de documentos PDF |
| `share_plus` | Compartir contenidos entre aplicaciones |
| `path_provider` | Acceso al sistema de archivos del dispositivo |
| `equatable` | Comparación eficiente de modelos de datos |

---

### Backend — CodeIgniter 4

| Tecnología | Detalle |
|---|---|
| Framework | CodeIgniter 4 |
| Lenguaje | PHP >= 8.1 |
| Base de datos | MySQL / MariaDB 10.11 |
| Arquitectura | API REST con patrón MVC |

---

### Inteligencia artificial

La aplicación integra servicios de inteligencia artificial generativa para asistir en tareas de planificación docente, generación de propuestas curriculares y diseño de situaciones de aprendizaje.

Servicios contemplados en esta versión:

- **Anthropic Claude** — Generación de contenido educativo estructurado y apoyo al diseño de programaciones didácticas.
- **OpenAI ChatGPT** — Diseño automatizado de planificaciones de curso, unidades didácticas y situaciones de aprendizaje.

La inteligencia artificial se utiliza como una capa de apoyo. Las respuestas generadas deben ser revisadas, aceptadas, modificadas o descartadas por el docente.

---

## Funcionalidades principales

### Gestión curricular

- **Ciclos formativos**: consulta y gestión de ciclos de Formación Profesional por familia profesional, nivel y código.
- **Módulos profesionales**: detalle completo de módulos con resultados de aprendizaje, criterios de evaluación y bloques de contenidos.
- **Competencias CPPS**: competencias profesionales, personales y sociales asociadas a cada ciclo.
- **Objetivos generales**: gestión de objetivos por ciclo formativo.
- **Cualificaciones y prospectivas**: relación con el Catálogo Nacional de Cualificaciones Profesionales y análisis de prospectiva del sector.

---

### Situaciones de aprendizaje

- Creación y edición de situaciones de aprendizaje vinculadas a módulos y docentes.
- Diseñador curricular con selección de resultados de aprendizaje, criterios de evaluación, contenidos, competencias, objetivos y metodologías.
- Planificación de sesiones dentro de cada situación de aprendizaje.
- Diseño de actividades asociadas a sesiones.
- Vinculación de instrumentos de evaluación.
- Vista previa y exportación de la situación de aprendizaje.
- Generación asistida mediante inteligencia artificial.
- Revisión, sincronización y validación docente de los elementos generados.

---

### Planificación temporal

- Planificador de curso para distribuir módulos y situaciones de aprendizaje a lo largo del curso académico.
- Gestión del horario semanal del docente.
- Diario de clase para registrar sesiones impartidas.

---

### Gestión de usuarios y centros

- Alta y gestión de centros educativos.
- Registro y autenticación de docentes.
- Gestión de alumnado por centro.
- Sistema de verificación de alumnado.
- Gestión de grupos.
- Gestión de matrículas.
- Asignación de docentes a módulos por curso académico.

---

### Otras funcionalidades

- Gestión de cursos académicos activos.
- Catálogo de familias profesionales y ramas de conocimiento.
- Catálogo de metodologías activas.
- Gestión de soft skills o competencias transversales.
- Integración de Objetivos de Desarrollo Sostenible.
- Integración de retos del siglo XXI.
- Configuración personalizada del usuario.

---

## Arquitectura

### Backend: API REST

El servidor expone una API REST bajo el prefijo `/api`, organizada en distintos grupos de recursos.

| Recurso | Endpoint base |
|---|---|
| Centros educativos | `/api/centros` |
| Docentes | `/api/docentes` |
| Alumnos | `/api/alumnos` |
| Ciclos formativos | `/api/ciclos` |
| Módulos | `/api/modulos` |
| Situaciones de aprendizaje | `/api/situaciones` |
| Resultados de aprendizaje | `/api/resultados` |
| Criterios de evaluación | `/api/criterios` |
| Bloques de contenidos | `/api/bloques` |
| Sesiones | `/api/sesiones` |
| Actividades | `/api/actividades` |
| Horarios | `/api/horarios` |
| Metodologías | `/api/metodologias` |
| Competencias CPPS | `/api/competencias` |
| Soft skills | `/api/softskills-items` |
| Cursos académicos | `/api/cursos` |

Para más información, consultar el archivo:

```text
API_ENDPOINTS_DOCUMENTATION.md
```

Formato de respuesta estándar:

```json
{
  "status": "success|error",
  "data": {},
  "message": "Mensaje descriptivo"
}
```

---

## Base de datos

La base de datos MySQL/MariaDB modela el dominio educativo de la aplicación mediante tablas relacionadas con centros, docentes, alumnado, ciclos formativos, módulos, resultados de aprendizaje, criterios de evaluación, contenidos, sesiones, actividades, evaluación, metodologías, ODS, retos del siglo XXI y soft skills.

Entre las tablas principales se encuentran:

```text
ACTIVIDAD
ALUMNO
ALUMNO_MODULO
BLOQUE_CONTENIDOS
CATEGORIA_SOFTSKILLS
CENTRO_EDUCATIVO
CICLO_FORMATIVO
CLASE_HORARIO
COMPETENCIA_CPPS
CONFIGURACION_USUARIO
CRITERIO_EVALUACION
CUALIFICACION
CURSO_ACADEMICO
DIARIO_CLASE
DOCENTE
ELEMENTO_BLOQUE
EVALUACION
EVALUACION_CE
EVALUACION_SOFTSKILLS
FAMILIA_PROFESIONAL
GRUPO
GRUPO_ALUMNO
METODOLOGIA
MODULO
MODULO_CICLO
MODULO_DOCENTE
OBJETIVO_GENERAL
ODS
ODS_META
PROSPECTIVA
RAMA_CONOCIMIENTO
RESULTADO_APRENDIZAJE
RETO_XXI
SESION
SESION_CE
SESION_COMPETENCIA
SESION_CONTENIDO
SESION_METODOLOGIA
SESION_OBJETIVO
SESION_ODS_META
SESION_RETO
SESION_SOFTSKILLS
SITUACION_APRENDIZAJE
SOFTSKILLS_ITEMS
```

---

## Instalación y configuración

### Requisitos previos

- Flutter SDK >= 3.9.2
- PHP >= 8.1
- Extensiones PHP: `intl`, `mbstring`, `json`, `mysqlnd`
- MySQL o MariaDB
- Composer

---

### Backend — CodeIgniter 4

1. Acceder al directorio del backend:

```bash
cd backend_codeigniter4
```

2. Instalar dependencias PHP:

```bash
composer install
```

3. Configurar el entorno copiando y editando el archivo `.env`:

```bash
cp env .env
```

4. Establecer las variables de conexión a la base de datos y el entorno de ejecución:

```text
CI_ENVIRONMENT = development
database.default.hostname = localhost
database.default.database = nombre_bd
database.default.username = usuario
database.default.password = contraseña
database.default.DBDriver = MySQLi
```

5. Importar la base de datos:

```bash
mysql -u usuario -p nombre_bd < ../db/dbs14850632.sql
```

6. Servir la aplicación:

```bash
php spark serve
```

---

### Aplicación Flutter

1. Acceder al directorio de la aplicación:

```bash
cd flutter_app
```

2. Instalar dependencias:

```bash
flutter pub get
```

3. Configurar la URL base de la API en:

```text
lib/services/api/api_config.dart
```

Ejemplo:

```dart
static const String baseUrl = 'https://tu-servidor.com/think_education/public';
```

4. Ejecutar la aplicación:

```bash
flutter run
```

---

## Librerías y recursos de terceros

El proyecto utiliza librerías y recursos de terceros para funcionalidades auxiliares. Estas librerías no forman parte del código original desarrollado para el TFE y se emplean conforme a sus respectivas licencias de uso.

Entre ellas se incluyen:

- jsPDF
- html2canvas
- Highlight.js
- Lucide Icons
- Paquetes de Flutter indicados en el archivo `pubspec.yaml`
- Dependencias PHP gestionadas mediante Composer

El código propio de la aplicación corresponde a la estructura funcional, lógica de planificación, integración curricular, gestión de estado, componentes de interfaz, sistema de exportación, integración con inteligencia artificial y organización del flujo de planificación docente.

---

## Licencia

Este proyecto se publica bajo la **Licencia MIT**.

El código fuente ha sido desarrollado por **Jesús Villarroya Lancis** como parte del **Trabajo de Fin de Estudios del Grado en Ingeniería Informática de la Universidad Internacional de La Rioja (UNIR)**.

Consulta el archivo `LICENSE` para más información.

```text
MIT License

Copyright (c) 2026 Jesús Villarroya Lancis

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## Contacto y soporte

Para consultas técnicas, sugerencias de mejora o comunicación de errores, se recomienda utilizar el sistema de **Issues de GitHub** asociado al repositorio del proyecto.

---

## Aviso sobre el estado del proyecto

Este repositorio recoge una primera versión funcional desarrollada con finalidad académica y demostrativa dentro del TFE.

La aplicación puede requerir ajustes adicionales antes de su uso en un entorno real de producción, especialmente en aspectos relacionados con seguridad, gestión avanzada de usuarios, protección de datos, despliegue, control de claves API, escalabilidad y validación pedagógica ampliada.
