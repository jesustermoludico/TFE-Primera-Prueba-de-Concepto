-- phpMyAdmin SQL Dump
-- version 4.9.11
-- https://www.phpmyadmin.net/
--
-- Servidor: db5018794902.hosting-data.io
-- Tiempo de generación: 17-06-2026 a las 13:40:27
-- Versión del servidor: 10.11.18-MariaDB-log
-- Versión de PHP: 7.4.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `dbs14850632`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ACTIVIDAD`
--

CREATE TABLE `ACTIVIDAD` (
  `id_actividad` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `actividad_titulo` varchar(300) NOT NULL,
  `actividad_descripcion` text DEFAULT NULL,
  `actividad_orden` int(11) DEFAULT 1,
  `actividad_fecha_creacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ACTIVIDAD`
--

INSERT INTO `ACTIVIDAD` (`id_actividad`, `id_sesion`, `actividad_titulo`, `actividad_descripcion`, `actividad_orden`, `actividad_fecha_creacion`) VALUES
(113, 140, 'Creación de un Documento HTML Básico', 'Los estudiantes deberán crear un documento HTML básico que incluya las secciones principales como encabezado, cuerpo y pie de página, utilizando etiquetas estándar de HTML.', 1, '2025-12-08 05:24:19'),
(114, 140, 'Análisis Comparativo de HTML y XHTML', 'En parejas, los estudiantes analizarán ejemplos proporcionados de documentos HTML y XHTML para identificar sus diferencias sintácticas y estructurales.', 2, '2025-12-08 05:24:19'),
(115, 141, 'Taller de aplicación de CSS en un documento HTML', 'En esta actividad, los estudiantes aplicarán hojas de estilo CSS para mejorar la apariencia de un documento HTML proporcionado. Se centrarán en la selección de selectores adecuados y propiedades de estilo para lograr una presentación visual coherente y atractiva.', 1, '2025-12-08 05:25:07'),
(116, 141, 'Exploración de un agregador de contenidos en línea', 'Los estudiantes investigarán y utilizarán un agregador de contenidos en línea para gestionar y organizar información de diversos canales. Deberán explorar las funcionalidades del agregador y evaluar su utilidad en un contexto empresarial.', 2, '2025-12-08 05:25:07'),
(120, 144, 'Taller práctico: Aplicación de CSS a un documento HTML', 'Los estudiantes aplicarán hojas de estilo CSS para mejorar la presentación de un documento HTML proporcionado, asegurando que cumpla con las especificaciones de diseño dadas.', 1, '2025-12-10 07:08:18'),
(121, 144, 'Exploración de ejemplos de sindicación de contenidos con XML', 'Los estudiantes investigarán ejemplos reales de sindicación de contenidos utilizando XML y presentarán sus hallazgos sobre la estructura y tecnología utilizada.', 2, '2025-12-10 07:08:18'),
(122, 144, 'Proyecto en grupo: Crear un canal de sindicación para un conjunto de datos', 'Los estudiantes trabajarán en grupos para crear y validar un canal de sindicación de contenidos para un conjunto de datos proporcionado, utilizando tecnologías actuales.', 3, '2025-12-10 07:08:18'),
(126, 145, 'Identificación de lenguajes de marcas y ventajas', 'Los estudiantes analizarán fragmentos de código para reconocer características y ventajas de los lenguajes de marcas.', 1, '2025-12-12 13:37:19'),
(127, 145, 'Uso de hojas de estilo en documentos web', 'En esta actividad, los estudiantes aplicarán hojas de estilo para mejorar la presentación de un documento HTML.', 2, '2025-12-12 13:37:19'),
(128, 146, 'Identificación y Análisis de Lenguajes de Marcas', 'Los estudiantes analizarán fragmentos de código para identificar características generales de los lenguajes de marcas y reconocerán las ventajas en el tratamiento de la información.', 1, '2025-12-12 13:40:21'),
(129, 146, 'Implementación de Hojas de Estilo', 'Los estudiantes aplicarán hojas de estilo en un proyecto web, identificando sus ventajas y mejorando el diseño de la interfaz.', 2, '2025-12-12 13:40:21'),
(130, 146, 'Desarrollo de Proyecto Web Colaborativo', 'Los estudiantes trabajarán en equipos para desarrollar un sitio web, fomentando la responsabilidad, el compromiso y la reflexión crítica.', 3, '2025-12-12 13:40:21'),
(142, 154, 'Análisis de fragmentos de código en lenguajes de marcas', 'Los estudiantes analizarán fragmentos de código de XML y HTML para identificar características y ventajas de los lenguajes de marcas.', 1, '2025-12-16 15:15:34'),
(143, 154, 'Exploración de XML y su estructura', 'Los estudiantes explorarán la estructura y sintaxis de XML para identificar documentos bien formados.', 2, '2025-12-16 15:15:34'),
(144, 154, 'Aplicación de lenguajes de marcas en la Web', 'Los estudiantes aplicarán lenguajes de marcas para la transmisión de información en la Web, analizando elementos HTML.', 3, '2025-12-16 15:15:34'),
(145, 154, 'Desarrollo y aplicación de XHTML y hojas de estilo', 'Los estudiantes desarrollarán documentos XHTML y aplicarán hojas de estilo para gestión de información web.', 4, '2025-12-16 15:15:34'),
(146, 143, 'Revisión de fragmentos de código HTML y XML', 'Los estudiantes analizarán fragmentos de código HTML y XML para identificar sus características y diferencias.', 1, '2026-01-02 10:20:39'),
(147, 143, 'Discusión en grupo sobre las diferencias y similitudes entre HTML y XML', 'Los estudiantes participarán en una discusión grupal para explorar las similitudes y diferencias entre HTML y XML.', 2, '2026-01-02 10:20:39'),
(148, 143, 'Ejercicio práctico: crear un documento HTML básico y validar su estructura', 'Los estudiantes crearán un documento HTML básico y validarán su estructura utilizando herramientas adecuadas.', 3, '2026-01-02 10:20:39');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ALUMNO`
--

CREATE TABLE `ALUMNO` (
  `id_alumno` int(11) NOT NULL,
  `id_centro` int(11) NOT NULL,
  `alumno_nombre` varchar(100) NOT NULL,
  `alumno_apellidos` varchar(200) NOT NULL,
  `alumno_email_corporativo` varchar(150) NOT NULL,
  `alumno_telefono` varchar(20) DEFAULT NULL,
  `alumno_fecha_nacimiento` date DEFAULT NULL,
  `alumno_activo` tinyint(1) DEFAULT 1,
  `alumno_verificado` tinyint(1) DEFAULT 1,
  `alumno_es_alumno_real` tinyint(1) DEFAULT 1,
  `alumno_fecha_creacion` timestamp NULL DEFAULT current_timestamp(),
  `alumno_fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ALUMNO`
--

INSERT INTO `ALUMNO` (`id_alumno`, `id_centro`, `alumno_nombre`, `alumno_apellidos`, `alumno_email_corporativo`, `alumno_telefono`, `alumno_fecha_nacimiento`, `alumno_activo`, `alumno_verificado`, `alumno_es_alumno_real`, `alumno_fecha_creacion`, `alumno_fecha_actualizacion`) VALUES
(1, 1, 'Pablo', 'González Martín', 'pablo.gonzalez@alumnos.iestecnologico.edu.es', '677111222', '2005-03-15', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(2, 1, 'Lucía', 'Pérez Romero', 'lucia.perez@alumnos.iestecnologico.edu.es', '677222333', '2005-07-22', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(3, 1, 'Marcos', 'López Blanco', 'marcos.lopez@alumnos.iestecnologico.edu.es', '677333444', '2006-01-10', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(4, 1, 'Sara', 'Muñoz Iglesias', 'sara.munoz@alumnos.iestecnologico.edu.es', '677444555', '2005-11-05', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(5, 1, 'Daniel', 'Sánchez Ortiz', 'daniel.sanchez@alumnos.iestecnologico.edu.es', '677555666', '2005-09-18', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(6, 1, 'Carmen', 'Ruiz Vázquez', 'carmen.ruiz@alumnos.iestecnologico.edu.es', '677666777', '2006-04-30', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(7, 1, 'Alejandro', 'Hernández Gil', 'alejandro.hernandez@alumnos.iestecnologico.edu.es', '677777888', '2005-12-25', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(8, 1, 'Elena', 'Morales Castro', 'elena.morales@alumnos.iestecnologico.edu.es', '677888999', '2005-06-14', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(9, 2, 'Miguel', 'Torres Prieto', 'miguel.torres@alumnos.cifpinnovacion.edu.es', '688111222', '2004-08-20', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52'),
(10, 2, 'Nuria', 'Ramírez Molina', 'nuria.ramirez@alumnos.cifpinnovacion.edu.es', '688222333', '2005-02-28', 1, 1, 1, '2025-10-13 06:53:52', '2025-10-13 06:53:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ALUMNO_MODULO`
--

CREATE TABLE `ALUMNO_MODULO` (
  `id_alumno_modulo` int(11) NOT NULL,
  `id_alumno` int(11) NOT NULL,
  `id_modulo` int(11) NOT NULL,
  `id_curso` int(11) NOT NULL,
  `alumno_modulo_fecha_matricula` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `BLOQUE_CONTENIDOS`
--

CREATE TABLE `BLOQUE_CONTENIDOS` (
  `id_bloque` int(11) NOT NULL,
  `id_modulo` int(11) NOT NULL,
  `contenido_titulo` varchar(300) NOT NULL,
  `contenido_orden` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `BLOQUE_CONTENIDOS`
--

INSERT INTO `BLOQUE_CONTENIDOS` (`id_bloque`, `id_modulo`, `contenido_titulo`, `contenido_orden`) VALUES
(49, 30, 'UF0373_13. Introducción y primeras aplicaciones', 1),
(50, 30, 'UF0373_23. Validación y transformación', 2),
(51, 30, 'UF0373_33. Tratamiento de información', 3);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CATEGORIA_SOFTSKILLS`
--

CREATE TABLE `CATEGORIA_SOFTSKILLS` (
  `id_categoria` int(11) NOT NULL,
  `sk_cat_nombre` varchar(200) NOT NULL,
  `sk_cat_descripcion` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `CATEGORIA_SOFTSKILLS`
--

INSERT INTO `CATEGORIA_SOFTSKILLS` (`id_categoria`, `sk_cat_nombre`, `sk_cat_descripcion`) VALUES
(1, 'Responsabilidad y compromiso', 'Evaluación del compromiso y actitud del alumno hacia el aprendizaje'),
(2, 'Gestión del tiempo y organización', 'Capacidad para gestionar el tiempo y organizarse eficazmente'),
(3, 'Comunicación', 'Habilidades de comunicación oral, escrita y digital'),
(4, 'Trabajo en equipo y liderazgo', 'Capacidad para trabajar en equipo y asumir roles de liderazgo'),
(5, 'Iniciativa y proactividad', 'Capacidad de anticipación, toma de decisiones y mejora continua'),
(6, 'Flexibilidad/Capacidad de adaptación', 'Adaptabilidad ante cambios y situaciones de estrés');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CENTRO_EDUCATIVO`
--

CREATE TABLE `CENTRO_EDUCATIVO` (
  `id_centro` int(11) NOT NULL,
  `ce_nombre` varchar(300) NOT NULL,
  `ce_codigo_centro` varchar(50) DEFAULT NULL,
  `ce_direccion` text DEFAULT NULL,
  `ce_ciudad` varchar(100) DEFAULT NULL,
  `ce_provincia` varchar(100) DEFAULT NULL,
  `ce_codigo_postal` varchar(10) DEFAULT NULL,
  `ce_telefono` varchar(20) DEFAULT NULL,
  `ce_email` varchar(150) DEFAULT NULL,
  `ce_activo` tinyint(1) DEFAULT 1,
  `ce_fecha_creacion` timestamp NULL DEFAULT current_timestamp(),
  `ce_fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `CENTRO_EDUCATIVO`
--

INSERT INTO `CENTRO_EDUCATIVO` (`id_centro`, `ce_nombre`, `ce_codigo_centro`, `ce_direccion`, `ce_ciudad`, `ce_provincia`, `ce_codigo_postal`, `ce_telefono`, `ce_email`, `ce_activo`, `ce_fecha_creacion`, `ce_fecha_actualizacion`) VALUES
(1, 'IES Tecnológico de Madrid', 'CTR0013', 'Calle de la Tecnología, 25', 'Madrid', 'Madrid', '28015', '915551234', 'info@iestecnologico.edu.es', 0, '2025-10-13 06:53:52', '2025-10-13 16:45:29'),
(2, 'CIFP Innovación Digital', 'CTR002', 'Avenida Digital, 100', 'Barcelona', 'Barcelona', '08001', '934442211', 'contacto@cifpinnovacion.edu.es', 0, '2025-10-13 06:53:52', '2025-10-26 07:24:42'),
(5, 'Nombre', 'CRQ', 'DF', 'Tarazona', 'sdfsdfsdf', '23423', '234234234', 'sdfsdf@sdfsdf.se', 0, '2025-10-13 13:45:25', '2025-10-26 07:24:44'),
(7, 'Océano Atlántico', 'OBLUE', 'Avenida Ranillas, 23', 'Zaragoza', 'Zaragoza', '50012', '123123123', 'admin@gmail.com', 1, '2025-10-13 14:26:24', '2025-10-26 07:24:58'),
(10, 'Centro XXI', 'CODXXI', 'Cidorecn Terner, 2113', 'Madrid', 'Madrid', '28001', '+34 91 123 1231', 'info@centro.ud.es', 0, '2025-10-13 14:45:09', '2025-10-26 07:24:38');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CICLO_FORMATIVO`
--

CREATE TABLE `CICLO_FORMATIVO` (
  `id_ciclo` int(11) NOT NULL,
  `cf_nombre` varchar(300) NOT NULL,
  `cf_codigo_ciclo` varchar(50) DEFAULT NULL,
  `cf_nivel` varchar(50) NOT NULL,
  `cf_duracion_horas` int(11) DEFAULT 2000,
  `cf_creditos_ects` decimal(6,2) DEFAULT NULL,
  `cf_id_familia` int(11) NOT NULL,
  `cf_id_rama` int(11) NOT NULL,
  `cf_competencias_texto_inicial` text DEFAULT NULL,
  `cf_prospectiva_descripcion` text DEFAULT NULL,
  `cf_fecha_creacion` timestamp NULL DEFAULT current_timestamp(),
  `cf_fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Volcado de datos para la tabla `CICLO_FORMATIVO`
--

INSERT INTO `CICLO_FORMATIVO` (`id_ciclo`, `cf_nombre`, `cf_codigo_ciclo`, `cf_nivel`, `cf_duracion_horas`, `cf_creditos_ects`, `cf_id_familia`, `cf_id_rama`, `cf_competencias_texto_inicial`, `cf_prospectiva_descripcion`, `cf_fecha_creacion`, `cf_fecha_actualizacion`) VALUES
(12, 'Desarrollo de Aplicaciones Web', 'IFC301', 'Grado Superior', 2000, '120.00', 6, 6, 'La competencia general de este título consiste en desarrollar, implantar, y mantener aplicaciones Web, con independencia del modelo empleado y utilizando tecnologías específicas, garantizando el acceso a los datos de forma segura y cumpliendo los criterios de accesibilidad, usabilidad y calidad exigidas en los estándares establecidos.', 'El perfil profesional de este título evoluciona hacia una mayor integración de los sistemas de gestión e intercambio de información basados en tecnologías Web, siendo preciso que cada vez sean más estables y seguros. Para este perfil adquiere especial importancia asegurar la integridad, consistencia y accesibilidad de los datos.', '2025-10-26 08:59:52', '2025-10-26 08:59:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CLASE_HORARIO`
--

CREATE TABLE `CLASE_HORARIO` (
  `id_clase_horario` int(11) NOT NULL,
  `id_docente` int(11) NOT NULL,
  `id_grupo` int(11) DEFAULT NULL,
  `id_centro` int(11) NOT NULL,
  `horario_tipo` varchar(50) NOT NULL,
  `horario_titulo` varchar(300) NOT NULL,
  `horario_dia_semana` int(11) NOT NULL,
  `horario_hora_inicio` time NOT NULL,
  `horario_hora_fin` time NOT NULL,
  `horario_aula` varchar(100) DEFAULT NULL,
  `horario_observaciones` text DEFAULT NULL,
  `horario_color_hex` varchar(7) DEFAULT NULL,
  `horario_fecha_creacion` timestamp NULL DEFAULT current_timestamp()
) ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `COMPETENCIA_CPPS`
--

CREATE TABLE `COMPETENCIA_CPPS` (
  `id_competencia` int(11) NOT NULL,
  `id_ciclo` int(11) NOT NULL,
  `ccps_letra` varchar(5) NOT NULL,
  `ccps_descripcion` text NOT NULL,
  `ccps_orden` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `COMPETENCIA_CPPS`
--

INSERT INTO `COMPETENCIA_CPPS` (`id_competencia`, `id_ciclo`, `ccps_letra`, `ccps_descripcion`, `ccps_orden`) VALUES
(28, 12, 'a', 'Configurar y explotar sistemas informáticos, adaptando la configuración lógica del sistema según las necesidades de uso y los criterios establecidos.', 1),
(29, 12, 'b', 'Aplicar técnicas y procedimientos relacionados con la seguridad en sistemas, servicios y aplicaciones, cumpliendo el plan de seguridad.', 2),
(30, 12, 'c', 'Gestionar servidores de aplicaciones, adaptando su configuración en cada caso para permitir el despliegue de aplicaciones Web.', 3),
(31, 12, 'd', 'Gestionar bases de datos, interpretando su diseño lógico y verificando integridad, consistencia, seguridad y accesibilidad de los datos.', 4),
(32, 12, 'e', 'Desarrollar aplicaciones Web con acceso a bases de datos utilizando lenguajes, objetos de acceso y herramientas de mapeo adecuados a las especificaciones.', 5),
(33, 12, 'f', 'Integrar contenidos en la lógica de una aplicación Web, desarrollando componentes de acceso a datos adecuados a las especificaciones.', 6),
(34, 12, 'g', 'Desarrollar interfaces en aplicaciones Web de acuerdo con un manual de estilo, utilizando lenguajes de marcas y estándares Web.', 7),
(35, 12, 'h', 'Desarrollar componentes multimedia para su integración en aplicaciones Web, empleando herramientas específicas y siguiendo las especificaciones establecidas.', 8),
(36, 12, 'i', 'Integrar componentes multimedia en el interface de una aplicación Web, realizando el análisis de interactividad, accesibilidad y usabilidad de la aplicación.', 9),
(37, 12, 'j', 'Desarrollar e integrar componentes software en el entorno del servidor Web, empleando herramientas y lenguajes específicos, para cumplir las especificaciones de la aplicación.', 10),
(38, 12, 'k', 'Desarrollar servicios para integrar sus funciones en otras aplicaciones Web, asegurando su funcionalidad.', 11),
(39, 12, 'l', 'Integrar servicios y contenidos distribuidos en aplicaciones Web, asegurando su funcionalidad.', 12),
(40, 12, 'm', 'Completar planes de pruebas verificando el funcionamiento de los componentes software desarrollados, según las especificaciones.', 13),
(41, 12, 'n', 'Elaborar y mantener la documentación de los procesos de desarrollo, utilizando herramientas de generación de documentación y control de versiones.', 14),
(42, 12, 'o', 'Desplegar y distribuir aplicaciones Web en distintos ámbitos de implantación, verificando su comportamiento y realizando modificaciones.', 15),
(43, 12, 'p', 'Gestionar y/o realizar el mantenimiento de los recursos de su área en función de las cargas de trabajo y el plan de mantenimiento.', 16),
(44, 12, 'q', 'Adaptarse a las nuevas situaciones laborales, manteniendo actualizados los conocimientos científicos, técnicos y tecnológicos relativos a su entorno profesional, gestionando su formación y los recursos existentes en el aprendizaje a lo largo de la vida y utilizando las tecnologías de la información y la comunicación.', 17),
(45, 12, 'r', 'Resolver situaciones, problemas o contingencias con iniciativa y autonomía en el ámbito de su competencia, con creatividad, innovación y espíritu de mejora en el trabajo personal y en el de los miembros del equipo.', 18),
(46, 12, 's', 'Organizar y coordinar equipos de trabajo, supervisando el desarrollo del mismo, con responsabilidad, manteniendo relaciones fluidas y asumiendo el liderazgo, así como aportando soluciones a los conflictos grupales que se presentan.', 19),
(47, 12, 't', 'Comunicarse con sus iguales, superiores, clientes y personas bajo su responsabilidad utilizando vías eficaces de comunicación, transmitiendo la información o conocimientos adecuados, y respetando la autonomía y competencia de las personas que intervienen en el ámbito de su trabajo.', 20),
(48, 12, 'u', 'Generar entornos seguros en el desarrollo de su trabajo y el de su equipo, supervisando y aplicando los procedimientos de prevención de riesgos laborales y ambientales de acuerdo con lo establecido por la normativa y los objetivos de la empresa.', 21),
(49, 12, 'v', 'Supervisar y aplicar procedimientos de gestión de calidad, de accesibilidad universal y de diseño para todos, en las actividades profesionales incluidas en los procesos de producción o prestación de servicios.', 22),
(50, 12, 'w', 'Realizar la gestión básica para la creación y funcionamiento de una pequeña empresa y tener iniciativa en su actividad profesional con sentido de la responsabilidad social.', 23),
(51, 12, 'x', 'Ejercer sus derechos y cumplir con las obligaciones derivadas de su actividad profesional, de acuerdo con lo establecido en la legislación vigente, participando activamente en la vida económica, social y cultural.', 24);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CONFIGURACION_USUARIO`
--

CREATE TABLE `CONFIGURACION_USUARIO` (
  `id_configuracion` int(11) NOT NULL,
  `id_docente` int(11) NOT NULL,
  `config_tema` varchar(20) DEFAULT 'light',
  `config_idioma` varchar(10) DEFAULT 'es',
  `config_notificaciones` tinyint(1) DEFAULT 1,
  `config_fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Volcado de datos para la tabla `CONFIGURACION_USUARIO`
--

INSERT INTO `CONFIGURACION_USUARIO` (`id_configuracion`, `id_docente`, `config_tema`, `config_idioma`, `config_notificaciones`, `config_fecha_actualizacion`) VALUES
(1, 1, 'light', 'es', 1, '2025-10-13 06:53:52'),
(2, 2, 'dark', 'es', 1, '2025-10-13 06:53:52'),
(3, 3, 'light', 'es', 1, '2025-10-13 06:53:52'),
(4, 4, 'dark', 'es', 0, '2025-10-13 06:53:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CRITERIO_EVALUACION`
--

CREATE TABLE `CRITERIO_EVALUACION` (
  `id_ce` int(11) NOT NULL,
  `id_ra` int(11) NOT NULL,
  `ce_descripcion` text NOT NULL,
  `ce_orden` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `CRITERIO_EVALUACION`
--

INSERT INTO `CRITERIO_EVALUACION` (`id_ce`, `id_ra`, `ce_descripcion`, `ce_orden`) VALUES
(91, 40, 'a) Se han identificado las características generales de los lenguajes de marcas.', 1),
(92, 40, 'b) Se han reconocido las ventajas que proporcionan en el tratamiento de la información.', 2),
(93, 40, 'c) Se han clasificado los lenguajes de marcas e identificado los más relevantes.', 3),
(94, 40, 'd) Se han diferenciado sus ámbitos de aplicación.', 4),
(95, 40, 'e) Se ha reconocido la necesidad y los ámbitos específicos de aplicación de un lenguaje de marcas de propósito general.', 5),
(96, 40, 'f) Se han analizado las características propias del lenguaje XML.', 6),
(97, 40, 'g) Se ha identificado la estructura de un documento XML y sus reglas sintácticas.', 7),
(98, 40, 'h) Se ha contrastado la necesidad de crear documentos XML bien formados y la influencia en su procesamiento.', 8),
(99, 40, 'i) Se han identificado las ventajas que aportan los espacios de nombres.', 9),
(100, 41, 'a) Se han identificado y clasificado los lenguajes de marcas relacionados con la Web y sus diferentes versiones.', 1),
(101, 41, 'b) Se ha analizado la estructura de un documento HTML e identificado las secciones que lo componen.', 2),
(102, 41, 'c) Se ha reconocido la funcionalidad de las principales etiquetas y atributos del lenguaje HTML.', 3),
(103, 41, 'd) Se han establecido las semejanzas y diferencias entre los lenguajes HTML y XHTML.', 4),
(104, 41, 'e) Se ha reconocido la utilidad de XHTML en los sistemas de gestión de información.', 5),
(105, 41, 'f) Se han utilizado herramientas en la creación de documentos Web.', 6),
(106, 41, 'g) Se han identificado las ventajas que aporta la utilización de hojas de estilo.', 7),
(107, 41, 'h) Se han aplicado hojas de estilo.', 8),
(108, 42, 'a) Se han identificado las ventajas que aporta la sindicación de contenidos en la gestión y transmisión de la información.', 1),
(109, 42, 'b) Se han definido sus ámbitos de aplicación.', 2),
(110, 42, 'c) Se han analizado las tecnologías en que se basa la sindicación de contenidos.', 3),
(111, 42, 'd) Se ha identificado la estructura y la sintaxis de un canal de contenidos.', 4),
(112, 42, 'e) Se han creado y validado canales de contenidos.', 5),
(113, 42, 'f) Se ha comprobado la funcionalidad y el acceso a los canales.', 6),
(114, 42, 'g) Se han utilizado herramientas específicas como agregadores y directorios de canales.', 7),
(115, 43, 'a) Se ha establecido la necesidad de describir la información transmitida en los documentos XML y sus reglas.', 1),
(116, 43, 'b) Se han identificado las tecnologías relacionadas con la definición de documentos XML.', 2),
(117, 43, 'c) Se ha analizado la estructura y sintaxis específica utilizada en la descripción.', 3),
(118, 43, 'd) Se han creado descripciones de documentos XML.', 4),
(119, 43, 'e) Se han utilizado descripciones en la elaboración y validación de documentos XML.', 5),
(120, 43, 'f) Se han asociado las descripciones con los documentos.', 6),
(121, 43, 'g) Se han utilizado herramientas específicas.', 7),
(122, 43, 'h) Se han documentado las descripciones.', 8),
(123, 44, 'a) Se ha identificado la necesidad de la conversión de documentos XML.', 1),
(124, 44, 'b) Se han establecido ámbitos de aplicación.', 2),
(125, 44, 'c) Se han analizado las tecnologías implicadas y su modo de funcionamiento.', 3),
(126, 44, 'd) Se ha descrito la sintaxis específica utilizada en la conversión y adaptación de documentos XML.', 4),
(127, 44, 'e) Se han creado especificaciones de conversión.', 5),
(128, 44, 'f) Se han identificado y caracterizado herramientas específicas relacionadas con la conversión de documentos XML.', 6),
(129, 44, 'g) Se han realizado conversiones con distintos formatos de salida.', 7),
(130, 44, 'h) Se han documentado y depurado las especificaciones de conversión.', 8),
(131, 45, 'a) Se han identificado los principales métodos de almacenamiento de la información usada en documentos XML.', 1),
(132, 45, 'b) Se han identificado los inconvenientes de almacenar información en formato XML.', 2),
(133, 45, 'c) Se han establecido tecnologías eficientes de almacenamiento de información en función de sus características.', 3),
(134, 45, 'd) Se han utilizado SGBD relacionales en el almacenamiento de información en formato XML.', 4),
(135, 45, 'e) Se han utilizado técnicas específicas para crear documentos XML a partir de información almacenada en BBDD relacionales.', 5),
(136, 45, 'f) Se han identificado las características de los SGBD nativos XML.', 6),
(137, 45, 'g) Se han instalado y analizado SGBD nativos XML.', 7),
(138, 45, 'h) Se han utilizado técnicas para gestionar la información almacenada en BBDD nativas XML.', 8),
(139, 45, 'i) Se han identificado lenguajes y herramientas para el tratamiento y almacenamiento de información y su inclusión en documentos XML.', 9),
(140, 46, 'a) Se han reconocido las ventajas de los sistemas de gestión y planificación de recursos empresariales.', 1),
(141, 46, 'b) Se han evaluado las características de las principales aplicaciones de gestión empresarial.', 2),
(142, 46, 'c) Se han instalado aplicaciones de gestión empresarial.', 3),
(143, 46, 'd) Se han configurado y adaptado las aplicaciones.', 4),
(144, 46, 'e) Se ha establecido y verificado el acceso seguro a la información.', 5),
(145, 46, 'f) Se han generado informes.', 6),
(146, 46, 'g) Se han realizado tareas de integración con aplicaciones ofimáticas.', 7),
(147, 46, 'h) Se han realizado procedimientos de extracción de información para su tratamiento e incorporación a diversos sistemas.', 8),
(148, 46, 'i) Se han realizado tareas de asistencia y resolución de incidencias.', 9),
(149, 46, 'j) Se han elaborado documentos relativos a la explotación de la aplicación.', 10);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CUALIFICACION`
--

CREATE TABLE `CUALIFICACION` (
  `id_cualificacion` int(11) NOT NULL,
  `id_ciclo` int(11) NOT NULL,
  `cualificacion_tipo` varchar(20) DEFAULT NULL,
  `cualificacion_titulo_cualificacion` varchar(300) NOT NULL,
  `cualificacion_codigo` varchar(50) DEFAULT NULL,
  `cualificacion_titulo_asociado` varchar(300) DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CURSO_ACADEMICO`
--

CREATE TABLE `CURSO_ACADEMICO` (
  `id_curso` int(11) NOT NULL,
  `ca_anio_inicio` int(11) NOT NULL,
  `ca_anio_fin` int(11) NOT NULL,
  `ca_codigo` varchar(20) NOT NULL,
  `ca_activo` tinyint(1) DEFAULT 0,
  `ca_fecha_inicio` date DEFAULT NULL,
  `ca_fecha_fin` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `CURSO_ACADEMICO`
--

INSERT INTO `CURSO_ACADEMICO` (`id_curso`, `ca_anio_inicio`, `ca_anio_fin`, `ca_codigo`, `ca_activo`, `ca_fecha_inicio`, `ca_fecha_fin`) VALUES
(2, 2024, 2025, '2024-2025', 1, '2024-09-01', '2025-06-30'),
(3, 2025, 2026, '2025-2026', 0, '2025-09-01', '2026-06-30');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `DIARIO_CLASE`
--

CREATE TABLE `DIARIO_CLASE` (
  `id_diario` int(11) NOT NULL,
  `id_clase_horario` int(11) NOT NULL,
  `id_sesion` int(11) DEFAULT NULL,
  `diario_fecha` date NOT NULL,
  `diario_descripcion` text DEFAULT NULL,
  `diario_observaciones` text DEFAULT NULL,
  `diario_fecha_creacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `DOCENTE`
--

CREATE TABLE `DOCENTE` (
  `id_docente` int(11) NOT NULL,
  `id_centro` int(11) NOT NULL,
  `docente_nombre` varchar(100) NOT NULL,
  `docente_apellidos` varchar(200) NOT NULL,
  `docente_email` varchar(150) NOT NULL,
  `docente_password_hash` varchar(255) NOT NULL,
  `docente_telefono` varchar(20) DEFAULT NULL,
  `docente_activo` tinyint(1) DEFAULT 1,
  `docente_rol` varchar(50) DEFAULT 'docente',
  `docente_fecha_creacion` timestamp NULL DEFAULT current_timestamp(),
  `docente_fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Volcado de datos para la tabla `DOCENTE`
--

INSERT INTO `DOCENTE` (`id_docente`, `id_centro`, `docente_nombre`, `docente_apellidos`, `docente_email`, `docente_password_hash`, `docente_telefono`, `docente_activo`, `docente_rol`, `docente_fecha_creacion`, `docente_fecha_actualizacion`) VALUES
(1, 1, 'María', 'García López', 'maria.garcia@iestecnologico.edu.es', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5NU7LQv3c1yqB', '666111222', 0, 'admin_centro', '2025-10-13 06:53:52', '2025-12-04 06:28:51'),
(2, 1, 'Carlos', 'Martínez Ruiz', 'carlos.martinez@iestecnologico.edu.es', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5NU7LQv3c1yqB', '666222333', 0, 'coordinador', '2025-10-13 06:53:52', '2025-10-26 07:12:57'),
(3, 1, 'Ana', 'Fernández Sánchez', 'ana.fernandez@iestecnologico.edu.es', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5NU7LQv3c1yqB', '666333444', 0, 'docente', '2025-10-13 06:53:52', '2025-10-26 07:12:59'),
(4, 1, 'Javier Locale', 'Martínez López', 'javier.locale@iestecnologico.edu.es', '$2y$10$6FR.Wip0e6irHKPoiSJDW.tI.psTwaAlzmXAex8g2s/kFFbnbtpWC', '666444111', 0, 'admin_centro', '2025-10-13 06:53:52', '2025-10-26 07:13:01'),
(11, 7, 'Jesús', 'Villarroya Lancis', 'jesustermoludico@gmail.com', '$2y$10$YNx6li6lDv2JpTwAjp0FG.R8QP5Sa.Iuw/WrNmISRjOfPGO8.6EvC', '670205958', 1, 'docente', '2025-10-26 07:24:11', '2025-12-27 11:46:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ELEMENTO_BLOQUE`
--

CREATE TABLE `ELEMENTO_BLOQUE` (
  `id_elemento` int(11) NOT NULL,
  `id_bloque` int(11) NOT NULL,
  `elemento_contenidos_descripcion` text NOT NULL,
  `elemento_contenidos_orden` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ELEMENTO_BLOQUE`
--

INSERT INTO `ELEMENTO_BLOQUE` (`id_elemento`, `id_bloque`, `elemento_contenidos_descripcion`, `elemento_contenidos_orden`) VALUES
(415, 49, 'Reconocimiento de las características de lenguajes de marcas: clasificación.', 1),
(416, 49, 'XML: estructura y sintaxis.', 2),
(417, 49, 'Etiquetas.', 3),
(418, 49, 'Herramientas de edición.', 4),
(419, 49, 'Elaboración de documentos XML bien formados.', 5),
(420, 49, 'Utilización de espacios de nombres en XML.', 6),
(421, 49, 'Utilización de lenguajes de marcas en entornos web: identificación de etiquetas y atributos de HTML.', 7),
(422, 49, 'XHTML: diferencias sintácticas y estructurales con HTML.', 8),
(423, 49, 'Versiones de HTML y de XHTML.', 9),
(424, 49, 'Herramientas de diseño web.', 10),
(425, 49, 'Hojas de estilo.', 11),
(426, 50, 'Definición de esquemas y vocabularios en XML: métodos de definición de documentos.', 1),
(427, 50, 'Creación de descripciones.', 2),
(428, 50, 'Asociación con documentos XML.', 3),
(429, 50, 'Validación.', 4),
(430, 50, 'Herramientas de creación y validación.', 5),
(431, 50, 'Conversión y adaptación de documentos XML: técnicas de transformación.', 6),
(432, 50, 'Descripción de la estructura y de la sintaxis.', 7),
(433, 50, 'Utilización de plantillas.', 8),
(434, 50, 'Utilización de herramientas de procesamiento.', 9),
(435, 50, 'Elaboración de documentación.', 10),
(436, 51, 'Almacenamiento de información: sistemas de almacenamiento.', 1),
(437, 51, 'Inserción y extracción de información en XML.', 2),
(438, 51, 'Técnicas de búsqueda de información en documentos XML.', 3),
(439, 51, 'Lenguajes de consulta y manipulación.', 4),
(440, 51, 'Almacenamiento XML nativo.', 5),
(441, 51, 'Herramientas de tratamiento y almacenamiento de información en formato XML.', 6),
(442, 51, 'Sistemas de gestión empresarial: instalación.', 7),
(443, 51, 'Adaptación y configuración.', 8),
(444, 51, 'Integración de módulos.', 9),
(445, 51, 'Elaboración de informes.', 10),
(446, 51, 'Integración con aplicaciones ofimáticas.', 11),
(447, 51, 'Exportación de información.', 12);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `EVALUACION`
--

CREATE TABLE `EVALUACION` (
  `id_evaluacion` int(11) NOT NULL,
  `id_actividad` int(11) NOT NULL,
  `evaluacion_titulo` varchar(300) NOT NULL,
  `evaluacion_descripcion` text DEFAULT NULL COMMENT 'Pregunta a responder para evaluar',
  `evaluacion_tipo` enum('lista_control','lista_valoracion') NOT NULL COMMENT 'Tipo de instrumento',
  `evaluacion_vinculo` enum('ce','skills') NOT NULL COMMENT 'Indica a qué se vincula: CE o Skills',
  `evaluacion_evaluador` enum('profesor','alumno','coevaluacion') NOT NULL COMMENT 'Quién evalúa',
  `evaluacion_fecha_creacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `EVALUACION`
--

INSERT INTO `EVALUACION` (`id_evaluacion`, `id_actividad`, `evaluacion_titulo`, `evaluacion_descripcion`, `evaluacion_tipo`, `evaluacion_vinculo`, `evaluacion_evaluador`, `evaluacion_fecha_creacion`) VALUES
(143, 113, 'Evaluación de la Estructura del Documento HTML', '¿El estudiante ha identificado correctamente las secciones que componen un documento HTML? ¿Ha utilizado las etiquetas y atributos principales de HTML de manera correcta?', 'lista_control', 'ce', 'profesor', '2025-12-08 05:24:19'),
(144, 114, 'Comparación de HTML y XHTML', '¿Ha identificado el estudiante las diferencias sintácticas entre HTML y XHTML? ¿Ha reconocido la utilidad de XHTML en los sistemas de gestión de información?', 'lista_valoracion', 'ce', 'profesor', '2025-12-08 05:24:19'),
(145, 114, '', '¿Ha aprovechado el tiempo en clase?', 'lista_control', 'skills', 'profesor', '2025-12-08 05:24:19'),
(146, 115, 'Evaluación de uso de CSS en HTML', '¿Ha aplicado correctamente las hojas de estilo al documento HTML? ¿Ha utilizado selectores y propiedades adecuadas para mejorar la presentación del documento?', 'lista_valoracion', 'ce', 'profesor', '2025-12-08 05:25:07'),
(147, 116, 'Evaluación de uso de agregador de contenidos', '¿Ha sido capaz el grupo de identificar las ventajas que aporta la sindicación de contenidos en la gestión de información? ¿Ha utilizado herramientas específicas como agregadores de manera efectiva?', 'lista_control', 'ce', 'profesor', '2025-12-08 05:25:07'),
(151, 120, 'Evaluación de aplicación de CSS', '¿Ha aplicado correctamente las hojas de estilo al documento HTML? ¿Se han utilizado correctamente los selectores de CSS?', 'lista_valoracion', 'ce', 'profesor', '2025-12-10 07:08:18'),
(152, 121, 'Evaluación de la exploración de sindicación de contenidos', '¿Han identificado correctamente la estructura y la sintaxis de un canal de contenidos? ¿Se ha comprendido la tecnología en que se basa la sindicación?', 'lista_control', 'ce', 'profesor', '2025-12-10 07:08:18'),
(153, 122, 'Evaluación del canal de sindicación creado', '¿Se ha creado y validado correctamente el canal de sindicación? ¿Funciona adecuadamente el canal y se puede acceder a él?', 'lista_valoracion', 'ce', 'profesor', '2025-12-10 07:08:18'),
(163, 126, 'Evaluación CE: Reconocimiento de características', '¿Identifica las características generales de los lenguajes de marcas?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:37:19'),
(164, 126, 'Evaluación CE: Ventajas de los lenguajes', '¿Reconoce las ventajas en el tratamiento de la información?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:37:19'),
(165, 126, 'Evaluación Skill: Atención y participación', '¿Muestra atención y participación activa?', 'lista_valoracion', 'skills', 'profesor', '2025-12-12 13:37:19'),
(166, 127, 'Evaluación CE: Ventajas de hojas de estilo', '¿Identifica las ventajas de utilizar hojas de estilo?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:37:19'),
(167, 127, 'Evaluación CE: Aplicación de hojas de estilo', '¿Ha aplicado correctamente las hojas de estilo?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:37:19'),
(168, 127, 'Evaluación Skill: Control de impulsividad', '¿Controla la impulsividad durante la actividad?', 'lista_valoracion', 'skills', 'profesor', '2025-12-12 13:37:19'),
(169, 128, 'Evaluación CE: Características de lenguajes de marcas', '¿Identifica las características generales de los lenguajes de marcas?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:40:21'),
(170, 128, 'Evaluación CE: Ventajas en tratamiento de información', '¿Reconoce las ventajas de los lenguajes de marcas en el tratamiento de la información?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:40:21'),
(171, 129, 'Evaluación CE: Ventajas de hojas de estilo', '¿Identifica las ventajas de utilizar hojas de estilo?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:40:21'),
(172, 129, 'Evaluación CE: Aplicación de hojas de estilo', '¿Aplica correctamente las hojas de estilo?', 'lista_control', 'ce', 'profesor', '2025-12-12 13:40:21'),
(173, 130, 'Evaluación Skill: Atención y participación', '¿Participa activamente y muestra interés durante la actividad?', 'lista_valoracion', 'skills', 'profesor', '2025-12-12 13:40:21'),
(174, 130, 'Evaluación Skill: Control de impulsividad', '¿Controla la impulsividad y evita comentarios inapropiados?', 'lista_valoracion', 'skills', 'profesor', '2025-12-12 13:40:21'),
(216, 142, 'Evaluación CE: Identificación de características', '¿Identifica las características generales de los lenguajes de marcas?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(217, 142, 'Evaluación CE: Ventajas de los lenguajes', '¿Reconoce las ventajas en el tratamiento de la información?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(218, 142, 'Evaluación CE: Clasificación de lenguajes', '¿Clasifica correctamente los lenguajes de marcas?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(219, 142, 'Evaluación CE: Ámbitos de aplicación', '¿Diferencia los ámbitos de aplicación de los lenguajes?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(220, 142, 'Evaluación Skill: Priorización de tareas', '¿Prioriza tareas en función de su importancia?', 'lista_valoracion', 'skills', 'profesor', '2025-12-16 15:15:34'),
(221, 143, 'Evaluación CE: Necesidad de lenguajes generales', '¿Reconoce la necesidad de un lenguaje de marcas de propósito general?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(222, 143, 'Evaluación CE: Características de XML', '¿Analiza correctamente las características de XML?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(223, 143, 'Evaluación CE: Estructura de XML', '¿Identifica la estructura y reglas sintácticas de XML?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(224, 143, 'Evaluación CE: Documentos bien formados', '¿Contrasta la necesidad de documentos XML bien formados?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(225, 143, 'Evaluación Skill: Uso de herramientas de gestión', '¿Utiliza herramientas de gestión del tiempo?', 'lista_valoracion', 'skills', 'profesor', '2025-12-16 15:15:34'),
(226, 144, 'Evaluación CE: Ventajas de los espacios de nombres', '¿Identifica las ventajas de los espacios de nombres?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(227, 144, 'Evaluación CE: Clasificación de lenguajes web', '¿Clasifica los lenguajes de marcas y sus versiones web?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(228, 144, 'Evaluación CE: Estructura de HTML', '¿Analiza la estructura de un documento HTML?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(229, 144, 'Evaluación CE: Etiquetas HTML', '¿Reconoce la funcionalidad de etiquetas HTML?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(230, 144, 'Evaluación Skill: Gestión eficaz del tiempo', '¿Gestiona eficazmente el tiempo en el aula?', 'lista_valoracion', 'skills', 'profesor', '2025-12-16 15:15:34'),
(231, 145, 'Evaluación CE: Diferencias HTML y XHTML', '¿Establece diferencias entre HTML y XHTML?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(232, 145, 'Evaluación CE: Utilidad de XHTML', '¿Reconoce la utilidad de XHTML en gestión de información?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(233, 145, 'Evaluación CE: Creación de documentos web', '¿Utiliza herramientas para crear documentos web?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(234, 145, 'Evaluación CE: Ventajas de hojas de estilo', '¿Identifica ventajas de utilizar hojas de estilo?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(235, 145, 'Evaluación CE: Aplicación de hojas de estilo', '¿Aplica correctamente hojas de estilo?', 'lista_control', 'ce', 'profesor', '2025-12-16 15:15:34'),
(236, 145, 'Evaluación Skill: Organización y planificación', '¿Contribuye a la organización y planificación del equipo?', 'lista_valoracion', 'skills', 'profesor', '2025-12-16 15:15:34'),
(237, 146, 'Evaluación CE: Identificación de características', '¿Identifica las características generales de los lenguajes de marcas?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(238, 146, 'Evaluación CE: Diferenciación de ámbitos', '¿Diferencia los ámbitos de aplicación de los lenguajes de marcas?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(239, 146, 'Evaluación Skill: Gestión eficaz del tiempo', '¿Gestiona el tiempo eficazmente durante la actividad?', 'lista_valoracion', 'skills', 'profesor', '2026-01-02 10:20:39'),
(240, 146, 'Evaluación Skill: Uso de herramientas de gestión', '¿Utiliza herramientas de gestión del tiempo durante la actividad?', 'lista_valoracion', 'skills', 'profesor', '2026-01-02 10:20:39'),
(241, 147, 'Evaluación CE: Análisis de estructura HTML', '¿Analiza correctamente la estructura de un documento HTML?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(242, 147, 'Evaluación CE: Reconocimiento de etiquetas HTML', '¿Reconoce las etiquetas y atributos principales de HTML?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(243, 147, 'Evaluación Skill: Organización y planificación', '¿Contribuye a la organización y planificación del grupo?', 'lista_valoracion', 'skills', 'profesor', '2026-01-02 10:20:39'),
(244, 147, 'Evaluación Skill: Priorización de tareas', '¿Prioriza las tareas adecuadamente durante la discusión?', 'lista_valoracion', 'skills', 'profesor', '2026-01-02 10:20:39'),
(245, 148, 'Evaluación CE: Ventajas de hojas de estilo', '¿Identifica las ventajas de utilizar hojas de estilo?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(246, 148, 'Evaluación CE: Aplicación de hojas de estilo', '¿Aplica correctamente hojas de estilo al documento?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(247, 148, 'Evaluación CE: Análisis de tecnologías de sindicación', '¿Analiza las tecnologías de sindicación de contenidos?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(248, 148, 'Evaluación CE: Identificación de canal de contenidos', '¿Identifica la estructura de un canal de contenidos?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(249, 148, 'Evaluación CE: Creación de canales de contenidos', '¿Crea y valida un canal de contenidos?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39'),
(250, 148, 'Evaluación CE: Comprobación de funcionalidad de canales', '¿Comprueba la funcionalidad de un canal de contenidos?', 'lista_control', 'ce', 'profesor', '2026-01-02 10:20:39');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `EVALUACION_CE`
--

CREATE TABLE `EVALUACION_CE` (
  `id_evaluacion_ce` int(11) NOT NULL,
  `id_evaluacion` int(11) NOT NULL,
  `id_ce` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `EVALUACION_CE`
--

INSERT INTO `EVALUACION_CE` (`id_evaluacion_ce`, `id_evaluacion`, `id_ce`) VALUES
(238, 143, 101),
(239, 143, 102),
(240, 144, 103),
(241, 144, 104),
(243, 146, 100),
(242, 146, 101),
(244, 146, 102),
(245, 146, 103),
(246, 147, 104),
(247, 147, 105),
(248, 147, 106),
(255, 151, 106),
(256, 151, 107),
(257, 152, 110),
(258, 152, 111),
(259, 153, 112),
(260, 153, 113),
(269, 163, 91),
(270, 164, 92),
(271, 166, 106),
(272, 167, 107),
(273, 169, 91),
(274, 170, 92),
(275, 171, 106),
(276, 172, 107),
(311, 216, 91),
(312, 217, 92),
(313, 218, 93),
(314, 219, 94),
(315, 221, 95),
(316, 222, 96),
(317, 223, 97),
(318, 224, 98),
(319, 226, 99),
(320, 227, 100),
(321, 228, 101),
(322, 229, 102),
(323, 231, 103),
(324, 232, 104),
(325, 233, 105),
(326, 234, 106),
(327, 235, 107);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `EVALUACION_SOFTSKILLS`
--

CREATE TABLE `EVALUACION_SOFTSKILLS` (
  `id_evaluacion_softskills` int(11) NOT NULL,
  `id_evaluacion` int(11) NOT NULL,
  `id_softskills_items` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `EVALUACION_SOFTSKILLS`
--

INSERT INTO `EVALUACION_SOFTSKILLS` (`id_evaluacion_softskills`, `id_evaluacion`, `id_softskills_items`) VALUES
(105, 145, 5),
(106, 145, 8),
(108, 165, 1),
(109, 168, 4),
(110, 173, 1),
(111, 174, 4),
(119, 220, 7),
(120, 225, 6),
(121, 230, 5),
(122, 236, 8);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `FAMILIA_PROFESIONAL`
--

CREATE TABLE `FAMILIA_PROFESIONAL` (
  `id_familia` int(11) NOT NULL,
  `fp_nombre` varchar(200) NOT NULL,
  `fp_codigo` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `FAMILIA_PROFESIONAL`
--

INSERT INTO `FAMILIA_PROFESIONAL` (`id_familia`, `fp_nombre`, `fp_codigo`) VALUES
(6, 'Informática y Comunicaciones', 'IFC');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GRUPO`
--

CREATE TABLE `GRUPO` (
  `id_grupo` int(11) NOT NULL,
  `id_modulo_docente` int(11) NOT NULL,
  `id_curso` int(11) NOT NULL,
  `grupo_nombre` varchar(200) NOT NULL,
  `grupo_descripcion` text DEFAULT NULL,
  `fecha_creacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GRUPO_ALUMNO`
--

CREATE TABLE `GRUPO_ALUMNO` (
  `id_grupo_alumno` int(11) NOT NULL,
  `id_grupo` int(11) NOT NULL,
  `id_alumno` int(11) NOT NULL,
  `grupo_alumno_fecha_incorporacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `METODOLOGIA`
--

CREATE TABLE `METODOLOGIA` (
  `id_metodologia` int(11) NOT NULL,
  `metodologia_titulo` varchar(200) NOT NULL,
  `metodologia_descripcion` text NOT NULL,
  `metodologia_sugerencias_implementacion` text DEFAULT NULL,
  `metodologia_consejos` text DEFAULT NULL,
  `metodologia_categoria` varchar(100) DEFAULT NULL,
  `metodologia_activa` tinyint(1) DEFAULT 1,
  `metodologia_fecha_creacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `METODOLOGIA`
--

INSERT INTO `METODOLOGIA` (`id_metodologia`, `metodologia_titulo`, `metodologia_descripcion`, `metodologia_sugerencias_implementacion`, `metodologia_consejos`, `metodologia_categoria`, `metodologia_activa`, `metodologia_fecha_creacion`) VALUES
(1, 'Aprendizaje Basado en Proyectos (ABP)', 'Los estudiantes adquieren conocimientos y competencias trabajando durante un período prolongado en la investigación y respuesta a una pregunta, problema o desafío auténtico y complejo.', 'Definir un proyecto real que conecte con los intereses del alumnado. Establecer hitos claros. Utilizar herramientas de gestión de proyectos como Trello o Notion. Fomentar la autonomía pero proporcionar scaffolding cuando sea necesario.', 'Asegúrate de que el proyecto tenga un producto final tangible. Integra evaluación formativa continua. Permite que los estudiantes tomen decisiones sobre el proceso. Conecta con profesionales del sector si es posible.', 'Activo', 1, '2025-10-13 06:52:31'),
(2, 'Aprendizaje Basado en Problemas (PBL)', 'Metodología centrada en el aprendizaje mediante la resolución de problemas complejos y reales, donde los estudiantes trabajan en grupos pequeños para encontrar soluciones.', 'Presentar un problema mal estructurado que admita múltiples soluciones. Dividir en grupos de 4-6 estudiantes. El docente actúa como facilitador. Usar el ciclo: análisis del problema, identificar necesidades de aprendizaje, investigación, proponer soluciones.', 'El problema debe ser desafiante pero alcanzable. Fomenta que los alumnos identifiquen qué necesitan aprender. Utiliza casos reales de empresas o situaciones profesionales. Documenta el proceso, no solo la solución.', 'Activo', 1, '2025-10-13 06:52:31'),
(3, 'Flipped Classroom (Aula Invertida)', 'Los estudiantes estudian los contenidos teóricos en casa mediante videos o lecturas, y utilizan el tiempo de clase para actividades prácticas, resolución de dudas y trabajo colaborativo.', 'Crear o seleccionar videos de 5-15 minutos con los contenidos clave. Utilizar plataformas como Edpuzzle para insertar preguntas. En clase, dedicar tiempo a aplicación práctica, proyectos, debates. Comprobar que han visto el material previo.', 'No sobrecargues con material previo. Establece expectativas claras. Proporciona guías de visualización. Utiliza cuestionarios rápidos al inicio de clase para verificar. Aprovecha el tiempo presencial para lo que realmente necesita interacción.', 'Activo', 1, '2025-10-13 06:52:31'),
(4, 'Aprendizaje Cooperativo', 'Metodología que organiza las actividades del aula en experiencias sociales y académicas donde los estudiantes trabajan en grupos para alcanzar objetivos comunes.', 'Formar grupos heterogéneos de 3-5 personas. Asignar roles rotativos (coordinador, secretario, portavoz, controlador del tiempo). Establecer interdependencia positiva: el éxito individual depende del grupal. Usar técnicas como Jigsaw, Think-Pair-Share.', 'Define claramente los roles y responsabilidades. Evalúa tanto el proceso como el resultado. Enseña habilidades sociales explícitamente. Rota los grupos periódicamente. Incluye autoevaluación y coevaluación grupal.', 'Activo', 1, '2025-10-13 06:52:31'),
(5, 'Gamificación', 'Aplicación de mecánicas de juego en contextos educativos para aumentar la motivación y el engagement del alumnado.', 'Diseñar un sistema de puntos, niveles y recompensas. Crear narrativa inmersiva. Usar plataformas como Classcraft, Kahoot, Quizizz. Establecer desafíos progresivos. Incluir elementos de competición y colaboración. Feedback inmediato.', 'No confundir gamificación con juegos educativos. Balancea competición individual y colaboración. Los puntos deben tener sentido pedagógico. Permite múltiples caminos para el éxito. Celebra logros públicamente.', 'Activo', 1, '2025-10-13 06:52:31'),
(6, 'Aprendizaje Basado en Retos', 'Los estudiantes trabajan con problemas del mundo real sin una solución aparente, desarrollando soluciones innovadoras que pueden implementarse.', 'Identificar un reto real de la comunidad o sector profesional. Conectar con empresas o instituciones. Fase de investigación, ideación, prototipado y presentación. Usar metodologías de design thinking. Fomentar creatividad e innovación.', 'El reto debe ser auténtico y tener impacto real. Invita a expertos externos. Permite fallar y aprender del error. Documenta todo el proceso creativo. Presenta las soluciones a stakeholders reales.', 'Activo', 1, '2025-10-13 06:52:31'),
(7, 'Estudio de Casos', 'Análisis profundo de situaciones reales o simuladas del ámbito profesional para desarrollar habilidades de análisis, toma de decisiones y resolución de problemas.', 'Seleccionar casos relevantes del sector. Proporcionar información suficiente pero no excesiva. Guiar con preguntas clave. Trabajo individual seguido de discusión grupal. Contrastar diferentes soluciones. Conectar con teoría.', 'Elige casos actuales y contextualizados. Varía la complejidad progresivamente. No des la solución \"correcta\", enfócate en el razonamiento. Invita a profesionales a comentar casos. Archiva buenos casos para reutilizar.', 'Activo', 1, '2025-10-13 06:52:31'),
(8, 'Aprendizaje-Servicio', 'Metodología que combina procesos de aprendizaje y servicio a la comunidad, donde los estudiantes aprenden mientras trabajan en necesidades reales del entorno.', 'Identificar una necesidad social o comunitaria. Vincular con objetivos curriculares. Establecer alianzas con ONGs o instituciones. Planificar, ejecutar y evaluar el servicio. Reflexionar sobre la experiencia y el aprendizaje.', 'Asegura reciprocidad: la comunidad se beneficia y los alumnos aprenden. Integra reflexión crítica constante. Documenta el impacto social. Celebra los logros con la comunidad. Fomenta el compromiso cívico.', 'Activo', 1, '2025-10-13 06:52:31'),
(9, 'Design Thinking', 'Metodología de innovación centrada en las personas que utiliza herramientas de diseño para resolver problemas complejos de forma creativa.', 'Seguir las 5 fases: Empatizar, Definir, Idear, Prototipar, Testear. Usar post-its, mapas de empatía, prototipos rápidos.', 'Enfatiza la empatía con el usuario. Promueve ideación divergente antes de converger. Prototipos rápidos y baratos. Itera con feedback real.', 'Activo', 1, '2025-10-13 06:52:31'),
(10, 'Clase Magistral', 'Exposición oral del docente sobre un tema específico, transmitiendo conocimientos de forma estructurada y sistemática.', 'Preparar presentación clara con estructura lógica. Usar apoyos visuales. Intercalar preguntas. Limitar tramos a 15-20 minutos. Alternar con interacción.', 'Varía tono y ritmo. Usa ejemplos concretos. Conecta con previos. Proporciona esquemas. Combínala con otros métodos.', 'Pasivo', 1, '2025-10-13 06:52:31'),
(11, 'Trabajo Individual', 'Los estudiantes realizan tareas de forma autónoma, desarrollando responsabilidad personal y habilidades de autorregulación.', 'Objetivos claros y criterios. Recursos suficientes. Plazos razonables. Tutorías. Reflexión metacognitiva.', 'Ajusta dificultad. Feedback individual. Autonomía en tema/enfoque. Estrategias de autorregulación.', 'Individual', 1, '2025-10-13 06:52:31'),
(12, 'Trabajo por Parejas', 'Dos estudiantes trabajan juntos en una tarea, desarrollando habilidades de comunicación y colaboración.', 'Parejas equilibradas o elección guiada. Roles complementarios. Producto compartido. Think-Pair-Share. Rotación periódica.', 'Asegura participación equitativa. Facilita peer-tutoring. Menos conflictos que grupos grandes.', 'Colaborativo', 1, '2025-10-13 06:52:31'),
(13, 'Debate', 'Discusión formal sobre un tema con posturas contrapuestas y argumentos fundamentados.', 'Asignar posiciones. Fuentes fiables. Reglas y tiempos. Moderador. Réplicas. Cierre reflexivo.', 'Tema polémico pero respetuoso. Evidencias. Valora calidad argumental. Rota posiciones.', 'Activo', 1, '2025-10-13 06:52:31'),
(14, 'Simulaciones y Role-Playing', 'Representación de situaciones profesionales o sociales, asumiendo roles específicos.', 'Escenario realista. Roles definidos. Briefing. Observación. Debriefing analítico.', 'Errores sin consecuencias. Grabación para análisis. Rotación de roles.', 'Activo', 1, '2025-10-13 06:52:31'),
(15, 'Aprendizaje Basado en Investigación', 'Aprendizaje mediante proceso de investigación científica.', 'Pregunta de investigación. Revisión. Diseño. Datos. Conclusiones. Comunicación.', 'Busca fuentes fiables. Supervisa proceso. Permite réplicas. Publica resultados.', 'Activo', 1, '2025-10-13 06:52:31');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `MODULO`
--

CREATE TABLE `MODULO` (
  `id_modulo` int(11) NOT NULL,
  `modulo_titulo` varchar(300) NOT NULL,
  `modulo_descripcion` text DEFAULT NULL,
  `modulo_duracion_horas` int(11) NOT NULL,
  `modulo_creditos_ects` decimal(5,2) DEFAULT NULL,
  `modulo_codigo_identificador` varchar(50) DEFAULT NULL,
  `modulo_orientaciones_pedagogicas` text DEFAULT NULL,
  `modulo_fecha_creacion` timestamp NULL DEFAULT current_timestamp(),
  `modulo_fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `MODULO`
--

INSERT INTO `MODULO` (`id_modulo`, `modulo_titulo`, `modulo_descripcion`, `modulo_duracion_horas`, `modulo_creditos_ects`, `modulo_codigo_identificador`, `modulo_orientaciones_pedagogicas`, `modulo_fecha_creacion`, `modulo_fecha_actualizacion`) VALUES
(27, 'Sistemas informáticos', 'Este módulo profesional contiene la formación necesaria para desempeñar la función de explotación de sistemas informáticos.', 160, '10.00', '0483', 'La formación del módulo contribuye a alcanzar los objetivos generales a), b), q), s) y t), del ciclo formativo y las competencias profesionales, personales y sociales a), b) y q), del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(28, 'Bases de Datos', 'Este módulo profesional contiene la formación necesaria para desempeñar la función de programación de bases de datos.', 192, '11.00', '0484', 'La formación del módulo contribuye a alcanzar los objetivos generales c), e), f), p) y r) del ciclo formativo y las competencias b), c), e) y p), del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(29, 'Programación', 'Este módulo profesional contiene parte de la formación necesaria para desempeñar la función de programación de aplicaciones de propósito general en lenguajes orientados a objetos.', 256, '14.00', '0485', 'La formación del módulo contribuye a alcanzar los objetivos generales e), j), q) del ciclo formativo y las competencias a), e), f), i), j), v), y) y z) del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(30, 'Lenguajes de marcas y sistemas de gestión de información', 'Lenguajes de Marcas (0373) introduce los fundamentos y aplicaciones de los lenguajes de marcas en el tratamiento y la publicación de información.\r\n\r\nEl módulo aborda XML (estructura, sintaxis, espacios de nombres, validación con esquemas) y su procesamiento (transformaciones y conversión), el uso de HTML/XHTML y CSS en entornos web, la sindicación de contenidos (RSS/Atom, validación y agregación), y la gestión de información en XML (almacenamiento, consulta y bases de datos XML nativas). \r\n\r\nAdemás, se conecta con sistemas empresariales de gestión (ERP/CRM), cubriendo instalación, configuración, integración, seguridad de acceso, generación de informes y exportación de datos. Al finalizar, el alumnado será capaz de diseñar, validar, transformar y explotar información estructurada en XML y tecnologías relacionadas, integrándola en aplicaciones y servicios web.', 96, '7.00', '0373', 'Este módulo profesional contiene la formación necesaria para desempeñar la función de gestión y explotación de sistemas de información.\r\n\r\nLa gestión y explotación de sistemas de información incluye aspectos como:\r\n– La utilización de lenguajes de marcado en el tratamiento y transmisión de la información.\r\n– La publicación y difusión de información mediante tecnologías de sindicación de contenidos.\r\n– La caracterización de la información transmitida y almacenada.\r\n– La adaptación de la información a las tecnologías utilizadas en su presentación, transmisión y almacenamiento.\r\n– El almacenamiento y recuperación de la información.\r\n– La implantación y adaptación de sistemas de gestión empresarial.\r\nLas actividades profesionales asociadas a esta función se aplican en:\r\n– El almacenamiento y transmisión de la información.\r\n– La utilización de tecnologías web para la publicación y difusión de información.\r\n– La explotación de sistemas empresariales de gestión de información.\r\nLa formación del módulo contribuye a alcanzar los objetivos generales h), p) y r) del ciclo formativo y las competencias e), f), h) y p) del título.\r\n\r\nLas líneas de actuación en el proceso de enseñanza-aprendizaje que permiten alcanzar los objetivos del módulo versarán sobre:\r\n– La caracterización y transmisión de la información utilizando lenguajes de marcado.\r\n– La publicación y difusión de información en la web.\r\n– La utilización de técnicas de transformación y adaptación de la información.\r\n– El almacenamiento de la información.\r\n– La gestión de información en sistemas específicos orientados a entornos empresariales.', '2025-10-26 09:03:19', '2025-10-26 09:21:57'),
(31, 'Entornos de desarrollo', 'Este módulo profesional contiene parte de la formación necesaria para desempeñar la función de desarrollador de aplicaciones.', 96, '6.00', '0487', 'La formación del módulo contribuye a alcanzar los objetivos generales d), e), h), i) y j) del ciclo formativo y las competencias profesionales, personales y sociales d), f), h), i) y j) del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(32, 'Desarrollo Web en entorno cliente', 'Este módulo profesional contiene parte de la formación necesaria para desempeñar la función de desarrollo de aplicaciones destinadas a su ejecución por navegadores en entornos web.', 126, '9.00', '0612', 'La formación del módulo contribuye a alcanzar los objetivos generales f), g), i), q) y r) del ciclo formativo y las competencias a), e), k), n), p) y r) del titulo.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(33, 'Desarrollo Web en entorno servidor', 'Este módulo profesional contiene la formación necesaria para desempeñar la función de desarrollo de aplicaciones y servicios destinados a su ejecución por servidores en entornos Web.', 189, '12.00', '0613', 'La formación del módulo contribuye a alcanzar los objetivos generales c), d), f), g), h), I), m), n), ñ), q), s) y t) del ciclo formativo y las competencias c), d), f), g), h), k), I), m), n), ñ), y q) del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(34, 'Despliegue de aplicaciones Web', 'Este módulo profesional contiene la formación necesaria para desempeñar la función de despliegue de aplicaciones Web en un servidor.', 84, '5.00', '0614', 'La formación del módulo contribuye a alcanzar los objetivos generales c), d), o), p) y r) del ciclo formativo, y las competencias a), b), c), j), n), ñ) y q) del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(35, 'Diseño de interfaces WEB', 'Este módulo profesional contiene parte de la formación necesaria para desempeñar la función de desarrollo de aplicaciones destinadas a su ejecución por navegadores en entornos web.', 126, '9.00', '0615', 'La formación del módulo contribuye a alcanzar los objetivos generales i), j) k), q), y) y z) del ciclo formativo y las competencias e), g), h), i), m), n), y u) del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(36, 'Lengua extranjera profesional: inglés 1', 'Este módulo profesional contiene la formación necesaria para el desempeño de actividades relacionadas con el entorno profesional en el que el profesional va a ejercer su profesionalidad.', 64, '3.84', 'A052', 'Los contenidos del módulo contribuyen a alcanzar los objetivos generales del ciclo formativo, y las competencias del título.', '2025-10-26 09:03:19', '2025-10-26 09:11:38'),
(37, 'Lengua extranjera profesional: inglés 2', 'Este módulo profesional contiene la formación necesaria para el desempeño de actividades relacionadas con el entorno profesional en el que el profesional va a ejercer su profesionalidad.', 42, '2.52', 'A053', 'Los contenidos del módulo contribuyen a alcanzar los objetivos generales del ciclo formativo, y las competencias del título.', '2025-10-26 09:03:19', '2025-10-26 09:11:48'),
(38, 'Proyecto de desarrollo de aplicaciones Web', 'Este módulo profesional complementa la formación establecida para el resto de los módulos profesionales que integran el título en las funciones de análisis del contexto, diseño del proyecto y organización de la ejecución.', 40, '5.00', '0616', 'La formación del módulo se relaciona con la totalidad de los objetivos generales del ciclo y las competencias profesionales, personales y sociales del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(39, 'Formación y orientación laboral', 'Este módulo profesional contiene la formación necesaria para que el alumno pueda insertarse laboralmente y desarrollar su carrera profesional en el sector.', 96, '5.00', '0617', 'La formación de este módulo contribuye a alcanzar los objetivos generales y), z), y ab) del ciclo formativo y las competencias s), t) y x) del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(40, 'Empresa e iniciativa emprendedora', 'Este módulo profesional contiene la formación necesaria para desarrollar la propia iniciativa en el ámbito empresarial, tanto hacia el autoempleo como hacia la asunción de responsabilidades y funciones en el empleo por cuenta ajena.', 63, '4.00', '0618', 'La formación del módulo contribuye a alcanzar los objetivos generales aa) y ab) del ciclo formativo, y las competencias v) y x) del título.', '2025-10-26 09:03:19', '2025-10-26 09:03:19'),
(41, 'Formación en centros de trabajo', 'Este módulo profesional contribuye a completar las competencias, propias de este título, que se han alcanzado en el centro educativo o a desarrollar competencias características difíciles de conseguir en el mismo.', 370, '22.00', '0619', 'Este módulo profesional contribuye a completar las competencias, propias de este título, que se han alcanzado en el centro educativo o a desarrollar competencias características difíciles de conseguir en el mismo.', '2025-10-26 09:03:19', '2025-10-26 09:03:19');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `MODULO_CICLO`
--

CREATE TABLE `MODULO_CICLO` (
  `id_modulo_ciclo` int(11) NOT NULL,
  `id_modulo` int(11) NOT NULL,
  `id_ciclo` int(11) NOT NULL,
  `modulo_ciclo_principal` tinyint(1) DEFAULT 0,
  `modulo_ciclo_fecha_asociacion` timestamp NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `MODULO_CICLO`
--

INSERT INTO `MODULO_CICLO` (`id_modulo_ciclo`, `id_modulo`, `id_ciclo`, `modulo_ciclo_principal`, `modulo_ciclo_fecha_asociacion`) VALUES
(11, 27, 12, 0, '2025-10-26 09:04:21'),
(12, 28, 12, 0, '2025-10-26 09:04:21'),
(13, 29, 12, 0, '2025-10-26 09:04:21'),
(14, 30, 12, 0, '2025-10-26 09:04:21'),
(15, 31, 12, 0, '2025-10-26 09:04:21'),
(16, 32, 12, 0, '2025-10-26 09:04:21'),
(17, 33, 12, 0, '2025-10-26 09:04:21'),
(18, 34, 12, 0, '2025-10-26 09:04:21'),
(19, 35, 12, 0, '2025-10-26 09:04:21'),
(20, 36, 12, 0, '2025-10-26 09:04:21'),
(21, 37, 12, 0, '2025-10-26 09:04:21'),
(22, 38, 12, 0, '2025-10-26 09:04:21'),
(23, 39, 12, 0, '2025-10-26 09:04:21'),
(24, 40, 12, 0, '2025-10-26 09:04:21'),
(25, 41, 12, 0, '2025-10-26 09:04:21');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `MODULO_DOCENTE`
--

CREATE TABLE `MODULO_DOCENTE` (
  `id_modulo_docente` int(11) NOT NULL,
  `id_docente` int(11) NOT NULL,
  `id_modulo` int(11) NOT NULL,
  `id_curso` int(11) NOT NULL,
  `modulo_docente_fecha_asignacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `OBJETIVO_GENERAL`
--

CREATE TABLE `OBJETIVO_GENERAL` (
  `id_objetivo_general` int(11) NOT NULL,
  `id_ciclo` int(11) NOT NULL,
  `og_descripcion` text NOT NULL,
  `og_orden` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `OBJETIVO_GENERAL`
--

INSERT INTO `OBJETIVO_GENERAL` (`id_objetivo_general`, `id_ciclo`, `og_descripcion`, `og_orden`) VALUES
(21, 12, 'a) Ajustar la configuración lógica analizando las necesidades y criterios establecidos para configurar y explotar sistemas informáticos.', 1),
(22, 12, 'b) Identificar las necesidades de seguridad verificando el plan preestablecido para aplicar técnicas y procedimientos relacionados.', 2),
(23, 12, 'c) Instalar módulos analizando su estructura y funcionalidad para gestionar servidores de aplicaciones.', 3),
(24, 12, 'd) Ajustar parámetros analizando la configuración para gestionar servidores de aplicaciones.', 4),
(25, 12, 'e) Interpretar el diseño lógico verificando los parámetros establecidos para gestionar bases de datos.', 5),
(26, 12, 'f) Seleccionar lenguajes, objetos y herramientas interpretando las especificaciones para desarrollar aplicaciones Web con acceso a bases de datos.', 6),
(27, 12, 'g) Utilizar lenguajes, objetos y herramientas interpretando las especificaciones para desarrollar aplicaciones Web con acceso a bases de datos.', 7),
(28, 12, 'h) Generar componentes de acceso a datos, cumpliendo las especificaciones, para integrar contenidos en la lógica de una aplicación Web.', 8),
(29, 12, 'i) Utilizar lenguajes de marcas y estándares Web, asumiendo el manual de estilo, para desarrollar interfaces en aplicaciones Web.', 9),
(30, 12, 'j) Emplear herramientas y lenguajes específicos, siguiendo las especificaciones, para desarrollar componentes multimedia.', 10),
(31, 12, 'k) Evaluar la interactividad, accesibilidad y usabilidad de un interfaz, verificando los criterios preestablecidos, para integrar componentes multimedia en el interfaz de una aplicación.', 11),
(32, 12, 'l) Utilizar herramientas y lenguajes específicos, cumpliendo las especificaciones, para desarrollar e integrar componentes software en el entorno del servidor Web.', 12),
(33, 12, 'm) Emplear herramientas específicas, integrando la funcionalidad entre aplicaciones, para desarrollar servicios empleables en aplicaciones Web.', 13),
(34, 12, 'n) Evaluar servicios distribuidos ya desarrollados, verificando sus prestaciones y funcionalidad, para integrar servicios distribuidos en una aplicación Web.', 14),
(35, 12, 'ñ) Verificar los componentes de software desarrollados, analizando las especificaciones, para completar el plan de pruebas.', 15),
(36, 12, 'o) Utilizar herramientas específicas, cumpliendo los estándares establecidos, para elaborar y mantener la documentación de los procesos.', 16),
(37, 12, 'p) Establecer procedimientos verificando su funcionalidad, para desplegar y distribuir aplicaciones.', 17),
(38, 12, 'q) Programar y realizar actividades para gestionar el mantenimiento de los recursos informáticos.', 18),
(39, 12, 'r) Analizar y utilizar los recursos y oportunidades de aprendizaje relacionadas con la evolución científica, tecnológica y organizativa del sector y las tecnologías de la información y la comunicación, para mantener el espíritu de actualización y adaptación a nuevas situaciones laborales y personales.', 19),
(40, 12, 's) Desarrollar la creatividad, el espíritu de innovación para responder a los retos que se presentan en los procesos y la organización de trabajo y de la vida personal.', 20),
(41, 12, 't) Tomar decisiones de forma fundamentada analizando las variables implicadas, integrando saberes de distinto ámbito y aceptando los riesgos y la posibilidad de equivocación en las mismas, para afrontar y resolver distintas situaciones, problemas o contingencias.', 21),
(42, 12, 'u) Desarrollar técnicas de liderazgo, motivación, supervisión y comunicación en contextos de trabajo en grupo, para facilitar la organización y coordinación de equipos de trabajo.', 22),
(43, 12, 'v) Aplicar estrategias y técnicas de comunicación adaptándose a los contenidos que se van a transmitir, la finalidad y las características de los receptores, para asegurar la eficacia en los procesos de comunicación.', 23),
(44, 12, 'w) Evaluar situaciones de prevención de riesgos laborales y de protección ambiental, proponiendo y aplicando medidas de prevención personales y colectivas, de acuerdo a la normativa aplicable en los procesos del trabajo, para garantizar entornos seguros.', 24),
(45, 12, 'x) Identificar y proponer las acciones profesionales necesarias para dar respuesta a la accesibilidad universal y el diseño para todos.', 25),
(46, 12, 'y) Identificar y aplicar parámetros de calidad en los trabajos y actividades realizados en el proceso de aprendizaje, para valorar la cultura de la evaluación y de la calidad y ser capaces de supervisar y mejorar procedimientos de gestión de calidad.', 26),
(47, 12, 'z) Utilizar procedimientos relacionados con la cultura emprendedora, empresarial y de iniciativa profesional, para realizar la gestión básica de una pequeña empresa o emprender un trabajo.', 27),
(48, 12, 'aa) Reconocer sus derechos y deberes como agente activo en la sociedad, teniendo en cuenta el marco legal que regula las condiciones sociales y laborales, para participar como ciudadano democrático.', 28);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ODS`
--

CREATE TABLE `ODS` (
  `id_ods` int(11) NOT NULL,
  `ods_codigo` varchar(5) NOT NULL,
  `ods_titulo` varchar(300) NOT NULL,
  `ods_descripcion` text DEFAULT NULL,
  `ods_color_hex` varchar(7) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ODS`
--

INSERT INTO `ODS` (`id_ods`, `ods_codigo`, `ods_titulo`, `ods_descripcion`, `ods_color_hex`) VALUES
(1, '1', 'Fin de la pobreza', 'Poner fin a la pobreza en todas sus formas en todo el mundo.', '#E5243B'),
(2, '2', 'Hambre cero', 'Poner fin al hambre, lograr la seguridad alimentaria y la mejora de la nutrición y promover la agricultura sostenible.', '#DDA63A'),
(3, '3', 'Salud y bienestar', 'Garantizar una vida sana y promover el bienestar para todos en todas las edades.', '#4C9F38'),
(4, '4', 'Educación de calidad', 'Garantizar una educación inclusiva, equitativa y de calidad y promover oportunidades de aprendizaje durante toda la vida para todos.', '#C5192D'),
(5, '5', 'Igualdad de género', 'Lograr la igualdad entre los géneros y empoderar a todas las mujeres y las niñas.', '#FF3A21'),
(6, '6', 'Agua limpia y saneamiento', 'Garantizar la disponibilidad de agua y su gestión sostenible y el saneamiento para todos.', '#26BDE2'),
(7, '7', 'Energía asequible y no contaminante', 'Garantizar el acceso a una energía asequible, segura, sostenible y moderna para todos.', '#FCC30B'),
(8, '8', 'Trabajo decente y crecimiento económico', 'Promover el crecimiento económico sostenido, inclusivo y sostenible, el empleo pleno y productivo y el trabajo decente para todos.', '#A21942'),
(9, '9', 'Industria, innovación e infraestructura', 'Construir infraestructuras resilientes, promover la industrialización inclusiva y sostenible y fomentar la innovación.', '#FD6925'),
(10, '10', 'Reducción de las desigualdades', 'Reducir la desigualdad en y entre los países.', '#DD1367'),
(11, '11', 'Ciudades y comunidades sostenibles', 'Lograr que las ciudades y los asentamientos humanos sean inclusivos, seguros, resilientes y sostenibles.', '#FD9D24'),
(12, '12', 'Producción y consumo responsables', 'Garantizar modalidades de consumo y producción sostenibles.', '#BF8B2E'),
(13, '13', 'Acción por el clima', 'Adoptar medidas urgentes para combatir el cambio climático y sus efectos.', '#3F7E44'),
(14, '14', 'Vida submarina', 'Conservar y utilizar en forma sostenible los océanos, los mares y los recursos marinos para el desarrollo sostenible.', '#0A97D9'),
(15, '15', 'Vida de ecosistemas terrestres', 'Gestionar sosteniblemente los bosques, luchar contra la desertificación, detener e invertir la degradación de las tierras y detener la pérdida de biodiversidad.', '#56C02B'),
(16, '16', 'Paz, justicia e instituciones sólidas', 'Promover sociedades, justas, pacíficas e inclusivas.', '#00689D'),
(17, '17', 'Alianzas para lograr los objetivos', 'Revitalizar la Alianza Mundial para el Desarrollo Sostenible.', '#19486A');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ODS_META`
--

CREATE TABLE `ODS_META` (
  `id_meta` int(11) NOT NULL,
  `id_ods` int(11) NOT NULL,
  `meta_codigo` varchar(20) NOT NULL,
  `meta_descripcion` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ODS_META`
--

INSERT INTO `ODS_META` (`id_meta`, `id_ods`, `meta_codigo`, `meta_descripcion`) VALUES
(1, 1, '1.1', 'Para 2030, erradicar la pobreza extrema para todas las personas en el mundo, actualmente medida por un ingreso por persona inferior a 1,25 dólares de los Estados Unidos al día.'),
(2, 1, '1.2', 'Para 2030, reducir al menos a la mitad la proporción de hombres, mujeres y niños de todas las edades que viven en la pobreza en todas sus dimensiones con arreglo a las definiciones nacionales.'),
(3, 1, '1.3', 'Poner en práctica a nivel nacional sistemas y medidas apropiadas de protección social para todos, incluidos niveles mínimos, y, para 2030, lograr una amplia cobertura de los pobres y los vulnerables.'),
(4, 1, '1.4', 'Para 2030, garantizar que todos los hombres y mujeres, en particular los pobres y los vulnerables, tengan los mismos derechos a los recursos económicos, así como acceso a los servicios básicos, la propiedad y el control de las tierras y otros bienes, la herencia, los recursos naturales, las nuevas tecnologías apropiadas y los servicios financieros, incluida la microfinanciación.'),
(5, 1, '1.5', 'Para 2030, fomentar la resiliencia de los pobres y las personas que se encuentran en situaciones vulnerables y reducir su exposición y vulnerabilidad a los fenómenos extremos relacionados con el clima y otras crisis y desastres económicos, sociales y ambientales.'),
(6, 1, '1.a', 'Garantizar una movilización importante de recursos procedentes de diversas fuentes, incluso mediante la mejora de la cooperación para el desarrollo, a fin de proporcionar medios suficientes y previsibles a los países en desarrollo, en particular los países menos adelantados, para poner en práctica programas y políticas encaminados a poner fin a la pobreza en todas sus dimensiones.'),
(7, 1, '1.b', 'Crear marcos normativos sólidos en los planos nacional, regional e internacional, sobre la base de estrategias de desarrollo en favor de los pobres que tengan en cuenta las cuestiones de género, a fin de apoyar la inversión acelerada en medidas para erradicar la pobreza.'),
(8, 2, '2.1', 'Para 2030, poner fin al hambre y asegurar el acceso de todas las personas, en particular los pobres y las personas en situaciones vulnerables, incluidos los lactantes, a una alimentación sana, nutritiva y suficiente durante todo el año.'),
(9, 2, '2.2', 'Para 2030, poner fin a todas las formas de malnutrición, incluso logrando, a más tardar en 2025, las metas convenidas internacionalmente sobre el retraso del crecimiento y la emaciación de los niños menores de 5 años, y abordar las necesidades de nutrición de las adolescentes, las mujeres embarazadas y lactantes y las personas de edad.'),
(10, 2, '2.3', 'Para 2030, duplicar la productividad agrícola y los ingresos de los productores de alimentos en pequeña escala, en particular las mujeres, los pueblos indígenas, los agricultores familiares, los pastores y los pescadores, entre otras cosas mediante un acceso seguro y equitativo a las tierras, a otros recursos de producción e insumos, conocimientos, servicios financieros, mercados y oportunidades para la generación de valor añadido y empleos no agrícolas.'),
(11, 2, '2.4', 'Para 2030, asegurar la sostenibilidad de los sistemas de producción de alimentos y aplicar prácticas agrícolas resilientes que aumenten la productividad y la producción, contribuyan al mantenimiento de los ecosistemas, fortalezcan la capacidad de adaptación al cambio climático, los fenómenos meteorológicos extremos, las sequías, las inundaciones y otros desastres, y mejoren progresivamente la calidad del suelo y la tierra.'),
(12, 2, '2.5', 'Para 2020, mantener la diversidad genética de las semillas, las plantas cultivadas y los animales de granja y domesticados y sus especies silvestres conexas, entre otras cosas mediante una buena gestión y diversificación de los bancos de semillas y plantas a nivel nacional, regional e internacional, y promover el acceso a los beneficios que se deriven de la utilización de los recursos genéticos y los conocimientos tradicionales y su distribución justa y equitativa, como se ha convenido internacionalmente.'),
(13, 2, '2.a', 'Aumentar las inversiones, incluso mediante una mayor cooperación internacional, en la infraestructura rural, la investigación y los servicios de extensión agrícola, el desarrollo de tecnología y los bancos de genes de plantas y ganado a fin de mejorar la capacidad de producción agrícola en los países en desarrollo, en particular en los países menos adelantados.'),
(14, 2, '2.b', 'Corregir y prevenir las restricciones y distorsiones comerciales en los mercados agropecuarios mundiales, entre otras cosas mediante la eliminación paralela de todas las formas de subvenciones a las exportaciones agrícolas y todas las medidas de exportación con efectos equivalentes, de conformidad con el mandato de la Ronda de Doha para el Desarrollo.'),
(15, 2, '2.c', 'Adoptar medidas para asegurar el buen funcionamiento de los mercados de productos básicos alimentarios y sus derivados y facilitar el acceso oportuno a información sobre los mercados, en particular sobre las reservas de alimentos, a fin de ayudar a limitar la extrema volatilidad de los precios de los alimentos.'),
(16, 3, '3.1', 'Para 2030, reducir la tasa mundial de mortalidad materna a menos de 70 por cada 100.000 nacidos vivos.'),
(17, 3, '3.2', 'Para 2030, poner fin a las muertes evitables de recién nacidos y de niños menores de 5 años, logrando que todos los países intenten reducir la mortalidad neonatal al menos hasta 12 por cada 1.000 nacidos vivos, y la mortalidad de niños menores de 5 años al menos hasta 25 por cada 1.000 nacidos vivos.'),
(18, 3, '3.3', 'Para 2030, poner fin a las epidemias del SIDA, la tuberculosis, la malaria y las enfermedades tropicales desatendidas y combatir la hepatitis, las enfermedades transmitidas por el agua y otras enfermedades transmisibles.'),
(19, 3, '3.4', 'Para 2030, reducir en un tercio la mortalidad prematura por enfermedades no transmisibles mediante la prevención y el tratamiento y promover la salud mental y el bienestar.'),
(20, 3, '3.5', 'Fortalecer la prevención y el tratamiento del abuso de sustancias adictivas, incluido el uso indebido de estupefacientes y el consumo nocivo de alcohol.'),
(21, 3, '3.6', 'Para 2020, reducir a la mitad el número de muertes y lesiones causadas por accidentes de tráfico en el mundo.'),
(22, 3, '3.7', 'Para 2030, garantizar el acceso universal a los servicios de salud sexual y reproductiva, incluidos los de planificación de la familia, información y educación, y la integración de la salud reproductiva en las estrategias y los programas nacionales.'),
(23, 3, '3.8', 'Lograr la cobertura sanitaria universal, en particular la protección contra los riesgos financieros, el acceso a servicios de salud esenciales de calidad y el acceso a medicamentos y vacunas seguros, eficaces, asequibles y de calidad para todos.'),
(24, 3, '3.9', 'Para 2030, reducir sustancialmente el número de muertes y enfermedades producidas por productos químicos peligrosos y la contaminación del aire, el agua y el suelo.'),
(25, 3, '3.a', 'Fortalecer la aplicación del Convenio Marco de la Organización Mundial de la Salud para el Control del Tabaco en todos los países, según proceda.'),
(26, 3, '3.b', 'Apoyar las actividades de investigación y desarrollo de vacunas y medicamentos para las enfermedades transmisibles y no transmisibles que afectan primordialmente a los países en desarrollo y facilitar el acceso a medicamentos y vacunas esenciales asequibles de conformidad con la Declaración de Doha relativa al Acuerdo sobre los ADPIC y la Salud Pública.'),
(27, 3, '3.c', 'Aumentar sustancialmente la financiación de la salud y la contratación, el desarrollo, la capacitación y la retención del personal sanitario en los países en desarrollo, especialmente en los países menos adelantados y los pequeños Estados insulares en desarrollo.'),
(28, 3, '3.d', 'Reforzar la capacidad de todos los países, en particular los países en desarrollo, en materia de alerta temprana, reducción de riesgos y gestión de los riesgos para la salud nacional y mundial.'),
(29, 4, '4.1', 'Para 2030, asegurar que todas las niñas y todos los niños terminen la enseñanza primaria y secundaria, que ha de ser gratuita, equitativa y de calidad y producir resultados de aprendizaje pertinentes y efectivos.'),
(30, 4, '4.2', 'Para 2030, asegurar que todas las niñas y todos los niños tengan acceso a servicios de atención y desarrollo en la primera infancia y a una enseñanza preescolar de calidad, a fin de que estén preparados para la enseñanza primaria.'),
(31, 4, '4.3', 'Para 2030, asegurar el acceso igualitario de todos los hombres y las mujeres a una formación técnica, profesional и superior de calidad, incluida la enseñanza universitaria.'),
(32, 4, '4.4', 'Para 2030, aumentar considerablemente el número de jóvenes y adultos que tienen las competencias necesarias, en particular técnicas y profesionales, para acceder al empleo, el trabajo decente y el emprendimiento.'),
(33, 4, '4.5', 'Para 2030, eliminar las disparidades de género en la educación y asegurar el acceso igualitario a todos los niveles de la enseñanza y la formación profesional para las personas vulnerables, incluidas las personas con discapacidad, los pueblos indígenas y los niños en situaciones de vulnerabilidad.'),
(34, 4, '4.6', 'Para 2030, asegurar que todos los jóvenes y una proporción considerable de los adultos, tanto hombres como mujeres, estén alfabetizados y tengan nociones elementales de aritmética.'),
(35, 4, '4.7', 'Para 2030, asegurar que todos los alumnos adquieran los conocimientos teóricos y prácticos necesarios para promover el desarrollo sostenible, entre otras cosas mediante la educación para el desarrollo sostenible y los estilos de vida sostenibles, los derechos humanos, la igualdad de género, la promoción de una cultura de paz y no violencia, la ciudadanía mundial y la valoración de la diversidad cultural y la contribución de la cultura al desarrollo sostenible.'),
(36, 4, '4.a', 'Construir y adecuar instalaciones educativas que tengan en cuenta las necesidades de los niños y las personas con discapacidad y las diferencias de género, y que ofrezcan entornos de aprendizaje seguros, no violentos, inclusivos y eficaces para todos.'),
(37, 4, '4.b', 'Para 2020, aumentar considerablemente a nivel mundial el número de becas disponibles para los países en desarrollo, en particular los países menos adelantados, los pequeños Estados insulares en desarrollo y los países africanos, a fin de que sus estudiantes puedan matricularse en programas de enseñanza superior, incluidos programas de formación profesional y programas técnicos, científicos, de ingeniería y de tecnología de la información y las comunicaciones, de países desarrollados y otros países en desarrollo.'),
(38, 4, '4.c', 'Para 2030, aumentar considerablemente la oferta de docentes calificados, incluso mediante la cooperación internacional para la formación de docentes en los países en desarrollo, especialmente los países menos adelantados y los pequeños Estados insulares en desarrollo.'),
(39, 5, '5.1', 'Poner fin a todas las formas de discriminación contra todas las mujeres y las niñas en todo el mundo.'),
(40, 5, '5.2', 'Eliminar todas las formas de violencia contra todas las mujeres y las niñas en los ámbitos público y privado, incluidas la trata y la explotación sexual y otros tipos de explotación.'),
(41, 5, '5.3', 'Eliminar todas las prácticas nocivas, como el matrimonio infantil, precoz y forzado y la mutilación genital femenina.'),
(42, 5, '5.4', 'Reconocer y valorar los cuidados y el trabajo doméstico no remunerados mediante servicios públicos, infraestructuras y políticas de protección social, y promoviendo la responsabilidad compartida en el hogar y la familia, según proceda en cada país.'),
(43, 5, '5.5', 'Asegurar la participación plena y efectiva de las mujeres y la igualdad de oportunidades de liderazgo a todos los niveles decisorios en la vida política, económica y pública.'),
(44, 5, '5.6', 'Asegurar el acceso universal a la salud sexual y reproductiva y los derechos reproductivos de conformidad con el Programa de Acción de la Conferencia Internacional sobre la Población y el Desarrollo, la Plataforma de Acción de Beijing y los documentos finales de sus conferencias de examen.'),
(45, 5, '5.a', 'Emprender reformas que otorguen a las mujeres igualdad de derechos a los recursos económicos, así como acceso a la propiedad y al control de la tierra y otros tipos de bienes, los servicios financieros, la herencia y los recursos naturales, de conformidad con las leyes nacionales.'),
(46, 5, '5.b', 'Mejorar el uso de la tecnología instrumental, en particular la tecnología de la información y las comunicaciones, para promover el empoderamiento de las mujeres.'),
(47, 5, '5.c', 'Aprobar y fortalecer políticas acertadas y leyes aplicables para promover la igualdad de género y el empoderamiento de todas las mujeres y las niñas a todos los niveles.'),
(48, 6, '6.1', 'Para 2030, lograr el acceso universal y equitativo al agua potable, a un precio asequible para todos.'),
(49, 6, '6.2', 'Para 2030, lograr el acceso a servicios de saneamiento e higiene adecuados y equitativos para todos y poner fin a la defecación al aire libre, prestando especial atención a las necesidades de las mujeres y las niñas y las personas en situaciones de vulnerabilidad.'),
(50, 6, '6.3', 'Para 2030, mejorar la calidad del agua reduciendo la contaminación, eliminando el vertimiento y minimizando la emisión de productos químicos y materiales peligrosos, reduciendo a la mitad el porcentaje de aguas residuales sin tratar y aumentando considerablemente el reciclado y la reutilización sin riesgos a nivel mundial.'),
(51, 6, '6.4', 'Para 2030, aumentar considerablemente el uso eficiente de los recursos hídricos en todos los sectores y asegurar la sostenibilidad de la extracción y el abastecimiento de agua dulce para hacer frente a la escasez de agua y reducir considerablemente el número de personas que sufren falta de agua.'),
(52, 6, '6.5', 'Para 2030, implementar la gestión integrada de los recursos hídricos a todos los niveles, incluso mediante la cooperación transfronteriza, según proceda.'),
(53, 6, '6.6', 'Para 2020, proteger y restablecer los ecosistemas relacionados con el agua, incluidos los bosques, las montañas, los humedales, los ríos, los acuíferos y los lagos.'),
(54, 6, '6.a', 'Para 2030, ampliar la cooperación internacional y el apoyo prestado a los países en desarrollo para la creación de capacidad en actividades y programas relativos al agua y el saneamiento, como los de captación de agua, desalinización, uso eficiente de los recursos hídricos, tratamiento de aguas residuales, reciclado y tecnologías de reutilización.'),
(55, 6, '6.b', 'Apoyar y fortalecer la participación de las comunidades locales en la mejora de la gestión del agua y el saneamiento.'),
(56, 7, '7.1', 'Para 2030, garantizar el acceso universal a servicios energéticos asequibles, fiables y modernos.'),
(57, 7, '7.2', 'Para 2030, aumentar considerablemente la proporción de energía renovable en el conjunto de fuentes energéticas.'),
(58, 7, '7.3', 'Para 2030, duplicar la tasa mundial de mejora de la eficiencia energética.'),
(59, 7, '7.a', 'Para 2030, aumentar la cooperación internacional para facilitar el acceso a la investigación y la tecnología relativas a la energía limpia, incluidas las fuentes renovables, la eficiencia energética y las tecnologías avanzadas y menos contaminantes de combustibles fósiles, y promover la inversión en infraestructura energética y tecnologías limpias.'),
(60, 7, '7.b', 'Para 2030, ampliar la infraestructura y mejorar la tecnología para prestar servicios energéticos modernos y sostenibles para todos en los países en desarrollo, en particular los países menos adelantados, los pequeños Estados insulares en desarrollo y los países en desarrollo sin litoral, en consonancia con sus respectivos programas de apoyo.'),
(61, 8, '8.1', 'Mantener el crecimiento económico per capita de conformidad con las circunstancias nacionales y, en particular, un crecimiento del producto interno bruto de al menos el 7% anual en los países menos adelantados.'),
(62, 8, '8.2', 'Lograr niveles más elevados de productividad económica mediante la diversificación, la modernización tecnológica y la innovación, entre otras cosas centrándose en los sectores con gran valor añadido y un uso intensivo de la mano de obra.'),
(63, 8, '8.3', 'Promover políticas orientadas al desarrollo que apoyen las actividades productivas, la creación de puestos de trabajo decentes, el emprendimiento, la creatividad y la innovación, y fomentar la formalización y el crecimiento de las microempresas y las pequeñas y medianas empresas, incluso mediante el acceso a servicios financieros.'),
(64, 8, '8.4', 'Mejorar progresivamente, para 2030, la producción y el consumo eficientes de los recursos mundiales y procurar desvincular el crecimiento económico de la degradación del medio ambiente, conforme al Marco Decenal de Programas sobre Modalidades de Consumo y Producción Sostenibles, empezando por los países desarrollados.'),
(65, 8, '8.5', 'Para 2030, lograr el empleo pleno y productivo y el trabajo decente para todas las mujeres y los hombres, incluidos los jóvenes y las personas con discapacidad, así como la igualdad de remuneración por trabajo de igual valor.'),
(66, 8, '8.6', 'Para 2020, reducir considerablemente la proporción de jóvenes que no están empleados y no cursan estudios ni reciben capacitación.'),
(67, 8, '8.7', 'Adoptar medidas inmediatas y eficaces para erradicar el trabajo forzoso, poner fin a las formas contemporáneas de esclavitud y la trata de personas y asegurar la prohibición y eliminación de las peores formas de trabajo infantil, incluidos el reclutamiento y la utilización de niños soldados, y, para 2025, poner fin al trabajo infantil en todas sus formas.'),
(68, 8, '8.8', 'Proteger los derechos laborales y promover un entorno de trabajo seguro y sin riesgos para todos los trabajadores, incluidos los trabajadores migrantes, en particular las mujeres migrantes y las personas con empleos precarios.'),
(69, 8, '8.9', 'Para 2030, elaborar y poner en práctica políticas encaminadas a promover un turismo sostenible que cree puestos de trabajo y promueva la cultura y los productos locales.'),
(70, 8, '8.10', 'Fortalecer la capacidad de las instituciones financieras nacionales para fomentar y ampliar el acceso a los servicios bancarios, financieros y de seguros para todos.'),
(71, 8, '8.a', 'Aumentar el apoyo a la iniciativa de ayuda para el comercio en los países en desarrollo, en particular los países menos adelantados, incluso mediante el Marco Integrado Mejorado para la Asistencia Técnica a los Países Menos Adelantados en Materia de Comercio.'),
(72, 8, '8.b', 'Para 2020, desarrollar y poner en marcha una estrategia mundial para el empleo de los jóvenes y aplicar el Pacto Mundial para el Empleo de la Organización Internacional del Trabajo.'),
(73, 9, '9.1', 'Desarrollar infraestructuras fiables, sostenibles, resilientes y de calidad, incluidas infraestructuras regionales y transfronterizas, para apoyar el desarrollo económico y el bienestar humano, haciendo especial hincapié en el acceso asequible y equitativo para todos.'),
(74, 9, '9.2', 'Promover una industrialización inclusiva y sostenible y, para 2030, aumentar significativamente la contribución de la industria al empleo y al producto interno bruto, de acuerdo con las circunstancias nacionales, y duplicar esa contribución en los países menos adelantados.'),
(75, 9, '9.3', 'Aumentar el acceso de las pequeñas industrias y otras empresas, particularmente en los países en desarrollo, a los servicios financieros, incluidos créditos asequibles, y su integración en las cadenas de valor y los mercados.'),
(76, 9, '9.4', 'Para 2030, modernizar la infraestructura y reconvertir las industrias para que sean sostenibles, utilizando los recursos con mayor eficacia y promoviendo la adopción de tecnologías y procesos industriales limpios y ambientalmente racionales, y logrando que todos los países adopten medidas de acuerdo con sus capacidades respectivas.'),
(77, 9, '9.5', 'Aumentar la investigación científica y mejorar la capacidad tecnológica de los sectores industriales de todos los países, en particular los países en desarrollo, entre otras cosas fomentando la innovación y aumentando considerablemente, para 2030, el número de personas que trabajan en investigación y desarrollo por millón de habitantes, así como los gastos de los sectores público y privado en investigación y desarrollo.'),
(78, 9, '9.a', 'Facilitar el desarrollo de infraestructuras sostenibles y resilientes en los países en desarrollo mediante un mayor apoyo financiero, tecnológico y técnico a los países africanos, los países menos adelantados, los países en desarrollo sin litoral y los pequeños Estados insulares en desarrollo.'),
(79, 9, '9.b', 'Apoyar el desarrollo de tecnologías, la investigación y la innovación nacionales en los países en desarrollo, incluso garantizando un entorno normativo propicio a la diversificación industrial y la adición de valor a los productos básicos, entre otras cosas.'),
(80, 9, '9.c', 'Aumentar significativamente el acceso a la tecnología de la información y las comunicaciones y esforzarse por proporcionar acceso universal y asequible a Internet en los países menos adelantados para 2020.'),
(81, 10, '10.1', 'Para 2030, lograr progresivamente y mantener el crecimiento de los ingresos del 40% más pobre de la población a una tasa superior a la media nacional.'),
(82, 10, '10.2', 'Para 2030, potenciar y promover la inclusión social, económica y política de todas las personas, independientemente de su edad, sexo, discapacidad, raza, etnia, origen, religión o situación económica u otra condición.'),
(83, 10, '10.3', 'Garantizar la igualdad de oportunidades y reducir la desigualdad de resultados, incluso eliminando las leyes, políticas y prácticas discriminatorias y promoviendo legislaciones, políticas y medidas adecuadas a ese respecto.'),
(84, 10, '10.4', 'Adoptar políticas, especialmente fiscales, salariales y de protección social, y lograr progresivamente una mayor igualdad.'),
(85, 10, '10.5', 'Mejorar la reglamentación y vigilancia de las instituciones y los mercados financieros mundiales y fortalecer la aplicación de esos reglamentos.'),
(86, 10, '10.6', 'Asegurar una mayor representación e intervención de los países en desarrollo en las decisiones adoptadas por las instituciones económicas y financieras internacionales para aumentar la eficacia, fiabilidad, rendición de cuentas y legitimidad de esas instituciones.'),
(87, 10, '10.7', 'Facilitar la migración y la movilidad ordenadas, seguras, regulares y responsables de las personas, incluso mediante la aplicación de políticas migratorias planificadas y bien gestionadas.'),
(88, 10, '10.a', 'Aplicar el principio del trato especial y diferenciado para los países en desarrollo, en particular los países menos adelantados, de conformidad con los acuerdos de la Organización Mundial del Comercio.'),
(89, 10, '10.b', 'Fomentar la asistencia oficial para el desarrollo y las corrientes financieras, incluida la inversión extranjera directa, para los Estados con mayores necesidades, en particular los países menos adelantados, los países africanos, los pequeños Estados insulares en desarrollo y los países en desarrollo sin litoral, en consonancia con sus planes y programas nacionales.'),
(90, 10, '10.c', 'Para 2030, reducir a menos del 3% los costos de transacción de las remesas de los migrantes y eliminar los corredores de remesas con costos superiores al 5%.'),
(91, 11, '11.1', 'Para 2030, asegurar el acceso de todas las personas a viviendas y servicios básicos adecuados, seguros y asequibles y mejorar los barrios marginales.'),
(92, 11, '11.2', 'Para 2030, proporcionar acceso a sistemas de transporte seguros, asequibles, accesibles y sostenibles для todos y mejorar la seguridad vial, en particular mediante la ampliación del transporte público, prestando especial atención a las necesidades de las personas en situación de vulnerabilidad, las mujeres, los niños, las personas con discapacidad y las personas de edad.'),
(93, 11, '11.3', 'Para 2030, aumentar la urbanización inclusiva y sostenible y la capacidad para la planificación y la gestión participativas, integradas y sostenibles de los asentamientos humanos en todos los países.'),
(94, 11, '11.4', 'Redoblar los esfuerzos para proteger y salvaguardar el patrimonio cultural y natural del mundo.'),
(95, 11, '11.5', 'Para 2030, reducir significativamente el número de muertes causadas por los desastres, incluidos los relacionados con el agua, y de personas afectadas por ellos, y disminuir considerablemente las pérdidas económicas directas que provocan en comparación con el producto interno bruto mundial, haciendo especial hincapié en la protección de los pobres y las personas en situaciones de vulnerabilidad.'),
(96, 11, '11.6', 'Para 2030, reducir el impacto ambiental negativo per capita de las ciudades, incluso prestando especial atención a la calidad del aire y la gestión de los desechos municipales y de otro tipo.'),
(97, 11, '11.7', 'Para 2030, proporcionar acceso universal a zonas verdes y espacios públicos seguros, inclusivos y accesibles, en particular para las mujeres y los niños, las personas de edad y las personas con discapacidad.'),
(98, 11, '11.a', 'Apoyar los vínculos económicos, sociales y ambientales positivos entre las zonas urbanas, periurbanas y rurales fortaleciendo la planificación del desarrollo nacional y regional.'),
(99, 11, '11.b', 'Para 2020, aumentar considerablemente el número de ciudades y asentamientos humanos que adoptan e implementan políticas y planes integrados para promover la inclusión, el uso eficiente de los recursos, la mitigación del cambio climático y la adaptación a él y la resiliencia ante los desastres, y desarrollar y poner en práctica, en consonancia con el Marco de Sendai para la Reducción del Riesgo de Desastres 2015-2030, la gestión integral de los riesgos de desastre a todos los niveles.'),
(100, 11, '11.c', 'Proporcionar apoyo a los países menos adelantados, incluso mediante asistencia financiera y técnica, para que puedan construir edificios sostenibles y resilientes utilizando materiales locales.'),
(101, 12, '12.1', 'Aplicar el Marco Decenal de Programas sobre Modalidades de Consumo y Producción Sostenibles, con la participación de todos los países y bajo el liderazgo de los países desarrollados, teniendo en cuenta el grado de desarrollo y las capacidades de los países en desarrollo.'),
(102, 12, '12.2', 'Para 2030, lograr la gestión sostenible y el uso eficiente de los recursos naturales.'),
(103, 12, '12.3', 'Para 2030, reducir a la mitad el desperdicio de alimentos per capita mundial en la venta al por menor y a nivel de los consumidores y reducir las pérdidas de alimentos en las cadenas de producción y suministro, incluidas las pérdidas posteriores a la cosecha.'),
(104, 12, '12.4', 'Para 2020, lograr la gestión ecológicamente racional de los productos químicos y de todos los desechos a lo largo de su ciclo de vida, de conformidad con los marcos internacionales convenidos, y reducir significativamente su liberación a la atmósfera, el agua y el suelo a fin de minimizar sus efectos adversos en la salud humana y el medio ambiente.'),
(105, 12, '12.5', 'Para 2030, reducir considerablemente la generación de desechos mediante actividades de prevención, reducción, reciclado y reutilización.'),
(106, 12, '12.6', 'Alentar a las empresas, en especial las grandes empresas y las empresas transnacionales, a que adopten prácticas sostenibles e incorporen información sobre la sostenibilidad en su ciclo de presentación de informes.'),
(107, 12, '12.7', 'Promover prácticas de adquisición pública que sean sostenibles, de conformidad con las políticas y prioridades nacionales.'),
(108, 12, '12.8', 'Para 2030, asegurar que las personas de todo el mundo tengan la información y los conocimientos pertinentes para el desarrollo sostenible y los estilos de vida en armonía con la naturaleza.'),
(109, 12, '12.a', 'Ayudar a los países en desarrollo a fortalecer su capacidad científica y tecnológica para avanzar hacia modalidades de consumo y producción más sostenibles.'),
(110, 12, '12.b', 'Elaborar y aplicar instrumentos para vigilar los efectos del turismo sostenible en el desarrollo, que cree puestos de trabajo y promueva la cultura y los productos locales.'),
(111, 12, '12.c', 'Racionalizar los subsidios ineficientes a los combustibles fósiles que fomentan el consumo antieconómico eliminando las distorsiones del mercado, de acuerdo con las circunstancias nacionales, incluso mediante la reestructuración de los sistemas tributarios y la eliminación gradual de los subsidios perjudiciales, cuando existan, para reflejar su impacto ambiental, teniendo plenamente en cuenta las necesidades y condiciones específicas de los países en desarrollo y minimizando los posibles efectos adversos en su desarrollo, de manera que se proteja a los pobres y a las comunidades afectadas.'),
(112, 13, '13.1', 'Fortalecer la resiliencia y la capacidad de adaptación a los riesgos relacionados con el clima y los desastres naturales en todos los países.'),
(113, 13, '13.2', 'Incorporar medidas relativas al cambio climático en las políticas, estrategias y planes nacionales.'),
(114, 13, '13.3', 'Mejorar la educación, la sensibilización y la capacidad humana e institucional respecto de la mitigación del cambio climático, la adaptación a él, la reducción de sus efectos y la alerta temprana.'),
(115, 13, '13.a', 'Cumplir el compromiso de los países desarrollados que son partes en la Convención Marco de las Naciones Unidas sobre el Cambio Climático de lograr para el año 2020 el objetivo de movilizar conjuntamente 100.000 millones de dólares anuales procedentes de todas las fuentes a fin de atender las necesidades de los países en desarrollo respecto de la adopción de medidas concretas de mitigación y la transparencia de su aplicación y poner en pleno funcionamiento el Fondo Verde para el Clima capitalizándolo lo antes posible.'),
(116, 13, '13.b', 'Promover mecanismos para aumentar la capacidad para la planificación y gestión eficaces en relación con el cambio climático en los países menos adelantados y los pequeños Estados insulares en desarrollo, haciendo particular hincapié en las mujeres, los jóvenes y las comunidades locales y marginadas.'),
(117, 14, '14.1', 'Para 2025, prevenir y reducir de forma significativa la contaminación marina de todo tipo, en particular la producida por actividades realizadas en tierra, incluidos los detritos marinos y la polución por nutrientes.'),
(118, 14, '14.2', 'Para 2020, gestionar y proteger sosteniblemente los ecosistemas marinos y costeros para evitar efectos adversos importantes, incluso fortaleciendo su resiliencia, y adoptar medidas para restaurarlos a fin de restablecer la salud y la productividad de los océanos.'),
(119, 14, '14.3', 'Minimizar y abordar los efectos de la acidificación de los océanos, incluso mediante una mayor cooperación científica a todos los niveles.'),
(120, 14, '14.4', 'Para 2020, reglamentar eficazmente la explotación pesquera y poner fin a la pesca excesiva, la pesca ilegal, no declarada y no reglamentada y las prácticas pesqueras destructivas, y aplicar planes de gestión con fundamento científico a fin de restablecer las poblaciones de peces en el plazo más breve posible, al menos a niveles que puedan producir el máximo rendimiento sostenible de acuerdo con sus características biológicas.'),
(121, 14, '14.5', 'Para 2020, conservar al menos el 10% de las zonas costeras y marinas, de conformidad con las leyes nacionales y el derecho internacional y sobre la base de la mejor información científica disponible.'),
(122, 14, '14.6', 'Para 2020, prohibir ciertas formas de subvenciones a la pesca que contribuyen a la sobrecapacidad y la pesca excesiva, eliminar las subvenciones que contribuyen a la pesca ilegal, no declarada y no reglamentada y abstenerse de introducir nuevas subvenciones de esa índole, reconociendo que la negociación sobre las subvenciones a la pesca en el marco de la Organización Mundial del Comercio debe incluir un trato especial y diferenciado, apropiado y eficaz para los países en desarrollo y los países menos adelantados.'),
(123, 14, '14.7', 'Para 2030, aumentar los beneficios económicos que los pequeños Estados insulares en desarrollo y los países menos adelantados obtienen del uso sostenible de los recursos marinos, en particular mediante la gestión sostenible de la pesca, la acuicultura y el turismo.'),
(124, 14, '14.a', 'Aumentar los conocimientos científicos, desarrollar la capacidad de investigación y transferir tecnología marina, teniendo en cuenta los Criterios y Directrices para la Transferencia de Tecnología Marina de la Comisión Oceanográfica Intergubernamental, a fin de mejorar la salud de los océanos y potenciar la contribución de la biodiversidad marina al desarrollo de los países en desarrollo, en particular los pequeños Estados insulares en desarrollo y los países menos adelantados.'),
(125, 14, '14.b', 'Facilitar el acceso de los pescadores artesanales a los recursos marinos y los mercados.'),
(126, 14, '14.c', 'Mejorar la conservación y el uso sostenible de los océanos y sus recursos aplicando el derecho internacional reflejado en la Convención de las Naciones Unidas sobre el Derecho del Mar, que constituye el marco jurídico para la conservación y la utilización sostenible de los océanos y sus recursos, como se recuerda en el párrafo 158 del documento “El futuro que queremos”.'),
(127, 15, '15.1', 'Para 2020, velar por la conservación, el restablecimiento y el uso sostenible de los ecosistemas terrestres y los ecosistemas interiores de agua dulce y los servicios que proporcionan, en particular los bosques, los humedales, las montañas y las zonas áridas, en consonancia con las obligaciones contraídas en virtud de acuerdos internacionales.'),
(128, 15, '15.2', 'Para 2020, promover la gestión sostenible de todos los tipos de bosques, poner fin a la deforestación, recuperar los bosques degradados y aumentar considerablemente la forestación и la reforestación a nivel mundial.'),
(129, 15, '15.3', 'Para 2030, luchar contra la desertificación, rehabilitar las tierras y los suelos degradados, incluidas las tierras afectadas por la desertificación, la sequía y las inundaciones, y procurar lograr un mundo con una degradación neutra del suelo.'),
(130, 15, '15.4', 'Para 2030, velar por la conservación de los ecosistemas montañosos, incluida su diversidad biológica, a fin de mejorar su capacidad de proporcionar beneficios esenciales para el desarrollo sostenible.'),
(131, 15, '15.5', 'Adoptar medidas urgentes y significativas para reducir la degradación de los hábitats naturales, detener la pérdida de la diversidad biológica y, para 2020, proteger las especies amenazadas y evitar su extinción.'),
(132, 15, '15.6', 'Promover la participación justa y equitativa en los beneficios que se deriven de la utilización de los recursos genéticos y promover el acceso adecuado a esos recursos, como se ha convenido internacionalmente.'),
(133, 15, '15.7', 'Adoptar medidas urgentes para poner fin a la caza furtiva y el tráfico de especies protegidas de flora y fauna y abordar la demanda y la oferta ilegales de productos silvestres.'),
(134, 15, '15.8', 'Para 2020, adoptar medidas para prevenir la introducción de especies exóticas invasoras y reducir de forma significativa sus efectos en los ecosistemas terrestres y acuáticos y controlar o erradicar las especies prioritarias.'),
(135, 15, '15.9', 'Para 2020, integrar los valores de los ecosistemas y la diversidad biológica en la planificación nacional y local, los procesos de desarrollo, las estrategias de reducción de la pobreza y la contabilidad.'),
(136, 15, '15.a', 'Movilizar y aumentar de manera significativa los recursos financieros procedentes de todas las fuentes para conservar y utilizar de forma sostenible la diversidad biológica y los ecosistemas.'),
(137, 15, '15.b', 'Movilizar recursos considerables de todas las fuentes y a todos los niveles para financiar la gestión forestal sostenible y proporcionar incentivos adecuados a los países en desarrollo para que promuevan dicha gestión, en particular con miras a la conservación y la reforestación.'),
(138, 15, '15.c', 'Aumentar el apoyo mundial a la lucha contra la caza furtiva y el tráfico de especies protegidas, en particular aumentando la capacidad de las comunidades locales para promover oportunidades de subsistencia sostenibles.'),
(139, 16, '16.1', 'Reducir considerablemente todas las formas de violencia y las correspondientes tasas de mortalidad en todo el mundo.'),
(140, 16, '16.2', 'Poner fin al maltrato, la explotación, la trata y todas las formas de violencia y tortura contra los niños.'),
(141, 16, '16.3', 'Promover el estado de derecho en los planos nacional e internacional y garantizar la igualdad de acceso a la justicia para todos.'),
(142, 16, '16.4', 'Para 2030, reducir de manera significativa las corrientes financieras y de armas ilícitas, fortalecer la recuperación y devolución de los activos robados y luchar contra todas las formas de delincuencia organizada.'),
(143, 16, '16.5', 'Reducir sustancialmente la corrupcion y el soborno en todas sus formas.'),
(144, 16, '16.6', 'Crear a todos los niveles instituciones eficaces y transparentes que rindan cuentas.'),
(145, 16, '16.7', 'Garantizar la adopción en todos los niveles de decisiones inclusivas, participativas y representativas que respondan a las necesidades.'),
(146, 16, '16.8', 'Ampliar y fortalecer la participación de los países en desarrollo en las instituciones de gobernanza mundial.'),
(147, 16, '16.9', 'Para 2030, proporcionar acceso a una identidad jurídica para todos, en particular mediante el registro de nacimientos.'),
(148, 16, '16.10', 'Garantizar el acceso público a la información y proteger las libertades fundamentales, de conformidad con las leyes nacionales y los acuerdos internacionales.'),
(149, 16, '16.a', 'Fortalecer las instituciones nacionales pertinentes, incluso mediante la cooperación internacional, para crear a todos los niveles, particularmente en los países en desarrollo, la capacidad de prevenir la violencia y combatir el terrorismo y la delincuencia.'),
(150, 16, '16.b', 'Promover y aplicar leyes y políticas no discriminatorias en favor del desarrollo sostenible.'),
(151, 17, '17.1', 'Fortalecer la movilización de recursos internos, incluso mediante la prestación de apoyo internacional a los países en desarrollo, para mejorar la capacidad nacional de recaudar ingresos fiscales y de otra índole.'),
(152, 17, '17.2', 'Velar por que los países desarrollados cumplan plenamente sus compromisos en relación con la asistencia oficial para el desarrollo, incluido el compromiso de numerosos países desarrollados de alcanzar el objetivo de destinar el 0,7% del ingreso nacional bruto a la asistencia oficial para el desarrollo de los países en desarrollo y entre el 0,15% y el 0,20% a los países menos adelantados.'),
(153, 17, '17.3', 'Movilizar recursos financieros adicionales de múltiples fuentes para los países en desarrollo.'),
(154, 17, '17.4', 'Ayudar a los países en desarrollo a lograr la sostenibilidad de la deuda a largo plazo con políticas coordinadas orientadas a fomentar la financiación, el alivio y la reestructuración de la deuda, según proceda, y hacer frente a la deuda externa de los países pobres muy endeudados a fin de reducir el endeudamiento excesivo.'),
(155, 17, '17.5', 'Adoptar y aplicar sistemas de promoción de las inversiones en favor de los países menos adelantados.'),
(156, 17, '17.6', 'Mejorar la cooperación regional e internacional Norte-Sur, Sur-Sur y triangular en materia de ciencia, tecnología e innovación y el acceso a estas, y aumentar el intercambio de conocimientos en condiciones mutuamente convenidas, incluso mejorando la coordinación entre los mecanismos existentes, en particular a nivel de las Naciones Unidas, y mediante un mecanismo mundial de facilitación de la tecnología.'),
(157, 17, '17.7', 'Promover el desarrollo de tecnologías ecológicamente racionales y su transferencia, divulgación y difusión a los países en desarrollo en condiciones favorables, incluso en condiciones concesionarias y preferenciales, según lo convenido de mutuo acuerdo.'),
(158, 17, '17.8', 'Poner en pleno funcionamiento, a más tardar en 2017, el banco de tecnología y el mecanismo de apoyo a la ciencia, la tecnología y la innovación para los países menos adelantados y aumentar la utilización de tecnologías instrumentales, en particular la tecnología de la información y las comunicaciones.'),
(159, 17, '17.9', 'Aumentar el apoyo internacional para realizar actividades de creación de capacidad eficaces y específicas en los países en desarrollo a fin de respaldar los planes nacionales de cumplimiento de todos los Objetivos de Desarrollo Sostenible, incluso mediante la cooperación Norte-Sur, Sur-Sur y triangular.'),
(160, 17, '17.10', 'Promover un sistema de comercio multilateral universal, basado en normas, abierto, no discriminatorio y equitativo en el marco de la Organización Mundial del Comercio, incluso mediante la conclusión de las negociaciones en el marco del Programa de Doha para el Desarrollo.'),
(161, 17, '17.11', 'Aumentar de manera significativa las exportaciones de los países en desarrollo, en particular con miras a duplicar la participación de los países menos adelantados en las exportaciones mundiales para 2020.'),
(162, 17, '17.12', 'Lograr la consecución oportuna del acceso a los mercados libre de derechos y de contingentes de manera duradera para todos los países menos adelantados, de conformidad con las decisiones de la Organización Mundial del Comercio, incluso velando por que las normas de origen preferenciales aplicables a las importaciones de los países menos adelantados sean transparentes y sencillas y contribuyan a facilitar el acceso a los mercados.'),
(163, 17, '17.13', 'Aumentar la estabilidad macroeconómica mundial, incluso mediante la coordinación y coherencia de las políticas.'),
(164, 17, '17.14', 'Mejorar la coherencia de las políticas para el desarrollo sostenible.'),
(165, 17, '17.15', 'Respetar el margen normativo y el liderazgo de cada país para establecer y aplicar políticas de erradicación de la pobreza y desarrollo sostenible.'),
(166, 17, '17.16', 'Mejorar la Alianza Mundial para el Desarrollo Sostenible, complementada por alianzas entre múltiples interesados que movilicen e intercambien conocimientos, especialización, tecnología y recursos financieros, a fin de apoyar el logro de los Objetivos de Desarrollo Sostenible en todos los países, particularmente los países en desarrollo.'),
(167, 17, '17.17', 'Fomentar y promover la constitución de alianzas eficaces en las esferas pública, público-privada y de la sociedad civil, aprovechando la experiencia y las estrategias de obtención de recursos de las alianzas.'),
(168, 17, '17.18', 'Para 2020, mejorar el apoyo a la creación de capacidad prestado a los países en desarrollo, incluidos los países menos adelantados y los pequeños Estados insulares en desarrollo, para aumentar de forma significativa la disponibilidad de datos de alta calidad, oportunos y fiables desglosados por ingresos, sexo, edad, raza, etnia, estatus migratorio, discapacidad, ubicación geográfica y otras características pertinentes en los contextos nacionales.'),
(169, 17, '17.19', 'Para 2030, aprovechar las iniciativas existentes para elaborar indicadores que permitan medir los progresos en materia de desarrollo sostenible y que complementen el producto interno bruto, y apoyar la creación de capacidad estadística en los países en desarrollo.');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PROSPECTIVA`
--

CREATE TABLE `PROSPECTIVA` (
  `id_prospectiva` int(11) NOT NULL,
  `id_ciclo` int(11) NOT NULL,
  `prospectiva_descripcion` text NOT NULL,
  `prospectiva_orden` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `RAMA_CONOCIMIENTO`
--

CREATE TABLE `RAMA_CONOCIMIENTO` (
  `id_rama` int(11) NOT NULL,
  `rc_nombre` varchar(200) NOT NULL,
  `rc_codigo` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `RAMA_CONOCIMIENTO`
--

INSERT INTO `RAMA_CONOCIMIENTO` (`id_rama`, `rc_nombre`, `rc_codigo`) VALUES
(6, 'Ciencias y Tecnología', 'CT');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `RESULTADO_APRENDIZAJE`
--

CREATE TABLE `RESULTADO_APRENDIZAJE` (
  `id_ra` int(11) NOT NULL,
  `id_modulo` int(11) NOT NULL,
  `ra_descripcion` text NOT NULL,
  `ra_orden` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `RESULTADO_APRENDIZAJE`
--

INSERT INTO `RESULTADO_APRENDIZAJE` (`id_ra`, `id_modulo`, `ra_descripcion`, `ra_orden`) VALUES
(40, 30, '1. Reconoce las características de lenguajes de marcas analizando e interpretando fragmentos de código.', 1),
(41, 30, '2. Utiliza lenguajes de marcas para la transmisión de información a través de la Web analizando la estructura de los documentos e identificando sus elementos.', 2),
(42, 30, '3. Genera canales de contenidos analizando y utilizando tecnologías de sindicación.', 3),
(43, 30, '4. Establece mecanismos de validación para documentos XML utilizando métodos para definir su sintaxis y estructura.', 4),
(44, 30, '5. Realiza conversiones sobre documentos XML utilizando técnicas y herramientas de procesamiento.', 5),
(45, 30, '6. Gestiona información en formato XML analizando y utilizando tecnologías de almacenamiento y lenguajes de consulta.', 6),
(46, 30, '7. Trabaja con sistemas empresariales de gestión de información realizando tareas de importación, integración, aseguramiento y extracción de la información.', 7);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `RETO_XXI`
--

CREATE TABLE `RETO_XXI` (
  `id_reto` int(11) NOT NULL,
  `reto_titulo` varchar(300) NOT NULL,
  `reto_slug` varchar(120) NOT NULL,
  `reto_descripcion` text DEFAULT NULL,
  `reto_orden` int(11) DEFAULT NULL,
  `reto_activo` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `RETO_XXI`
--

INSERT INTO `RETO_XXI` (`id_reto`, `reto_titulo`, `reto_slug`, `reto_descripcion`, `reto_orden`, `reto_activo`) VALUES
(1, 'Emergencia Climática y Sostenibilidad', 'emergencia-climatica-sostenibilidad', 'Abordar el cambio climático mediante la descarbonización de la economía, la transición hacia energías renovables, la protección de la biodiversidad y la promoción de un modelo de desarrollo que no comprometa los recursos de las futuras generaciones.', 1, 1),
(2, 'Reducción de la Desigualdad y Brecha Social', 'reduccion-desigualdad-brecha-social', 'Combatir las crecientes disparidades económicas y sociales, garantizando un acceso equitativo a la educación, la sanidad, el empleo digno y la justicia para todas las personas, independientemente de su origen, género o condición.', 2, 1),
(3, 'Transformación Digital y Ética Tecnológica', 'transformacion-digital-etica-tecnologica', 'Navegar la revolución digital de forma inclusiva, cerrando la brecha digital y desarrollando marcos éticos para la inteligencia artificial, el big data y la ciberseguridad, protegiendo los derechos fundamentales en el entorno online.', 3, 1),
(4, 'Salud Global y Prevención de Pandemias', 'salud-global-prevencion-pandemias', 'Fortalecer los sistemas de salud a nivel mundial, mejorar la cooperación internacional para la vigilancia y respuesta ante pandemias, y garantizar el acceso universal a tratamientos y vacunas.', 4, 1),
(5, 'El Futuro del Trabajo y la Economía Inclusiva', 'futuro-trabajo-economia-inclusiva', 'Adaptar el mercado laboral a la automatización y la inteligencia artificial, fomentando el aprendizaje continuo (reskilling y upskilling) y creando nuevos modelos económicos que promuevan el empleo de calidad y la inclusión.', 5, 1),
(6, 'Gestión de Recursos Naturales y Economía Circular', 'gestion-recursos-economia-circular', 'Superar el modelo lineal de \"usar y tirar\", implementando una economía circular que minimice los residuos, gestione de forma sostenible recursos críticos como el agua y los minerales, y regenere los sistemas naturales.', 6, 1),
(7, 'Lucha contra la Desinformación y Polarización', 'lucha-desinformacion-polarizacion', 'Fomentar una sociedad informada y crítica, combatiendo la propagación de noticias falsas y discursos de odio que erosionan la confianza democrática y fomentan la polarización social.', 7, 1),
(8, 'Gestión de las Migraciones y Crisis Humanitarias', 'gestion-migraciones-crisis-humanitarias', 'Desarrollar políticas migratorias humanas, seguras y ordenadas para gestionar los flujos de personas desplazadas por conflictos, el cambio climático o la falta de oportunidades, garantizando sus derechos humanos.', 8, 1),
(9, 'Revolución Educativa para un Mundo Cambiante', 'revolucion-educativa-mundo-cambiante', 'Transformar los sistemas educativos para que preparen a las nuevas generaciones con las competencias clave del siglo XXI: pensamiento crítico, creatividad, colaboración, inteligencia emocional y adaptabilidad.', 9, 1),
(10, 'Desarrollo Urbano Sostenible e Inteligente', 'desarrollo-urbano-sostenible-inteligente', 'Diseñar y gestionar las ciudades, donde vivirá la mayor parte de la población mundial, para que sean más inclusivas, seguras, resilientes y ecológicas, utilizando la tecnología para mejorar la calidad de vida de sus habitantes.', 10, 1),
(11, 'Ciberseguridad y Resiliencia Digital', 'ciberseguridad-resiliencia-digital', 'Proteger infraestructuras críticas, datos personales y empresariales frente a ciberataques cada vez más sofisticados. Un reto directo para ASIR (bastionado de sistemas), SMR (seguridad de la red local) y DAW/DAM (desarrollo de código seguro).', 11, 1),
(12, 'Gestión del Big Data e IA Responsable', 'big-data-ia-responsable', 'Desarrollar y administrar los sistemas capaces de procesar volúmenes masivos de datos para alimentar modelos de Inteligencia Artificial de forma ética y sin sesgos. Implica a ASIR (infraestructura de datos), DAM (apps que consumen IA) y DAW (visualización de datos).', 12, 1),
(13, 'Despliegue y Seguridad del Internet de las Cosas (IoT)', 'despliegue-seguridad-iot', 'Construir y asegurar la red de miles de millones de dispositivos conectados, desde sensores industriales a domótica. Un campo para SMR (instalación), ASIR (gestión de red y servidores IoT) y DAM/DAW (apps de control y monitorización).', 13, 1),
(14, 'Soberanía del Dato y Computación en la Nube (Cloud)', 'soberania-dato-cloud-computing', 'Administrar la migración masiva de servicios a la nube, garantizando la seguridad, el cumplimiento normativo (GDPR) y la soberanía de los datos. El día a día de un perfil ASIR, y el entorno de despliegue principal para desarrolladores DAW y DAM.', 14, 1),
(15, 'Superación de la Brecha Digital y Accesibilidad Universal', 'superacion-brecha-digital-accesibilidad', 'Crear aplicaciones y sistemas intuitivos y accesibles para todos, incluyendo personas con discapacidades o con baja alfabetización digital. Un reto de diseño y desarrollo clave para DAW y DAM, apoyado por la infraestructura que gestiona SMR.', 15, 1),
(16, 'Infraestructura para el Teletrabajo y Colaboración Distribuida', 'infraestructura-teletrabajo-colaboracion', 'Diseñar, implementar y mantener las plataformas, redes seguras (VPNs) y sistemas de comunicación que permiten el trabajo remoto y la colaboración de equipos distribuidos geográficamente. Es una tarea central para perfiles ASIR y SMR.', 16, 1),
(17, 'Digitalización de la Industria y Servicios Públicos (E-Health, E-Gov)', 'digitalizacion-industria-servicios-publicos', 'La transformación digital completa de sectores como la sanidad, la administración pública o la industria 4.0. Requiere de desarrolladores (DAW/DAM) para crear las soluciones y de administradores (ASIR/SMR) para que funcionen sin fallos.', 17, 1),
(18, 'Descentralización de la Web y Tecnología Blockchain (Web3)', 'descentralizacion-web-blockchain-web3', 'Explorar y construir la siguiente generación de internet basada en redes descentralizadas, que promete mayor control del usuario sobre sus datos. Un reto para desarrolladores DAM/DAW (dApps) y administradores ASIR (gestión de nodos).', 18, 1),
(19, 'Computación Sostenible y Green IT', 'computacion-sostenible-green-it', 'Reducir la huella de carbono de la industria tecnológica, optimizando el consumo energético de los centros de datos y desarrollando software más eficiente. Compete a ASIR (gestión de CPDs) y a DAW/DAM (optimización de código).', 19, 1),
(20, 'Automatización de Sistemas y Procesos (DevOps)', 'automatizacion-sistemas-procesos-devops', 'Implementar una cultura y herramientas que automaticen el ciclo de vida del software, desde el desarrollo hasta la puesta en producción y el mantenimiento, para acelerar la entrega de valor. Es la unión perfecta entre el mundo del desarrollo (DAW/DAM) y el de sistemas (ASIR).', 20, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION`
--

CREATE TABLE `SESION` (
  `id_sesion` int(11) NOT NULL,
  `id_sda` int(11) NOT NULL,
  `sesion_numero_sesion` int(11) NOT NULL,
  `sesion_titulo` varchar(300) DEFAULT NULL,
  `sesion_objetivos` text DEFAULT NULL,
  `sesion_descripcion` text DEFAULT NULL,
  `sesion_fecha_creacion` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION`
--

INSERT INTO `SESION` (`id_sesion`, `id_sda`, `sesion_numero_sesion`, `sesion_titulo`, `sesion_objetivos`, `sesion_descripcion`, `sesion_fecha_creacion`) VALUES
(140, 51, 1, 'Introducción a Lenguajes de Marcado y su Aplicación en la Web', '• Identificar los lenguajes de marcado HTML y XHTML\n• Comprender la importancia de estos lenguajes en la transmisión de información en la Web\n• Aplicar conceptos básicos de HTML y XHTML para crear documentos básicos', 'En esta sesión, los estudiantes serán introducidos a los lenguajes de marcado HTML y XHTML, esenciales para la creación y transmisión de contenido en la Web. Se discutirá su importancia histórica y actual, así como sus principales diferencias y aplicaciones prácticas. La sesión incluirá ejemplos prácticos de cómo estructurar documentos web utilizando estos lenguajes.\n\nActividades:\n1. Discusión en clase sobre la evolución de los lenguajes de marcado\n2. Ejercicio práctico de creación de un documento HTML básico\n3. Análisis comparativo de ejemplos de HTML y XHTML', '2025-12-08 05:23:36'),
(141, 51, 2, 'Mejoramiento de la Presentación y Sindicación de Contenidos en la Web', '• Explorar el uso de hojas de estilo para mejorar la presentación de documentos web\n• Analizar las tecnologías de sindicación de contenidos\n• Integrar canales de contenido en sistemas empresariales utilizando herramientas específicas', 'Esta sesión se centrará en cómo utilizar hojas de estilo para mejorar la apariencia de los documentos web y en la tecnología de sindicación de contenidos, que permite gestionar y difundir información eficientemente. Los estudiantes aprenderán a aplicar hojas de estilo en proyectos web y explorarán cómo los canales de contenido pueden integrarse en sistemas empresariales mediante el uso de agregadores y directorios.\n\nActividades:\n1. Taller de aplicación de CSS en un documento HTML\n2. Exploración de un agregador de contenidos en línea\n3. Ejercicio de integración de un canal de contenido en un sistema de gestión', '2025-12-08 05:23:36'),
(143, 53, 1, 'Introducción a los Lenguajes de Marcado: HTML y XML', '• Identificar las características básicas de HTML y XML\n• Analizar la estructura de documentos HTML y XML\n• Explorar las ventajas de utilizar lenguajes de marcado en la gestión de información', 'En esta sesión, los estudiantes serán introducidos a los conceptos fundamentales de HTML y XML, dos de los lenguajes de marcado más utilizados en entornos digitales. Se discutirá la importancia de estos lenguajes en la gestión y transmisión de información, y se analizarán ejemplos prácticos de su aplicación. Además, se destacarán las ventajas de utilizar lenguajes de marcado en la creación de documentos bien formados.\n\nActividades:\n1. Revisión de fragmentos de código HTML y XML\n2. Discusión en grupo sobre las diferencias y similitudes entre HTML y XML\n3. Ejercicio práctico: crear un documento HTML básico y validar su estructura', '2025-12-10 07:07:11'),
(144, 53, 2, 'Aplicación Avanzada y Sindicación de Contenidos', '• Aplicar herramientas y hojas de estilo CSS para mejorar la presentación de documentos HTML\n• Explorar técnicas de sindicación de contenidos utilizando XML\n• Desarrollar habilidades para crear canales eficaces de difusión de información', 'Esta sesión se centra en la aplicación avanzada de HTML y XML para mejorar la presentación y la interoperabilidad de la información. Se introducirá a los estudiantes en el uso de hojas de estilo CSS para dar formato a los documentos HTML. Además, se explorará la sindicación de contenidos mediante XML, permitiendo a los estudiantes crear canales eficaces para la difusión de información. Se enfatizará en la aplicación práctica de estas tecnologías para enfrentar desafíos reales en la gestión de sistemas de información.\n\nActividades:\n1. Taller práctico: aplicar CSS a un documento HTML para mejorar su presentación\n2. Exploración de ejemplos de sindicación de contenidos con XML\n3. Proyecto en grupo: crear un canal de sindicación para un conjunto de datos', '2025-12-10 07:07:11'),
(145, 47, 1, 'Explorando los Fundamentos de los Lenguajes de Marcado y Sindicación de Contenidos', '• Comprender la estructura y sintaxis de los lenguajes de marcado, enfocándose en las diferencias entre HTML y XHTML\n• Identificar y analizar las funciones y ventajas de las tecnologías de sindicación de contenidos en la difusión de información\n• Desarrollar habilidades prácticas mediante la creación de una página web básica utilizando HTML y CSS, integrando conceptos de diseño coherente', 'En esta sesión introductoria, los estudiantes se sumergirán en los principios fundamentales de los lenguajes de marcado, abordando la estructura y sintaxis de HTML y las diferencias con XHTML. Se analizarán las características que hacen de estos lenguajes herramientas esenciales para la transmisión y presentación de información en la web. Además, se explorarán las tecnologías de sindicación de contenidos como RSS y Atom, comprendiendo su papel crucial en la publicación y difusión eficiente de información. Los estudiantes participarán en una discusión grupal para reflexionar sobre las aplicaciones de HTML y CSS en el diseño moderno de sitios web, favoreciendo un aprendizaje colaborativo. A través de ejemplos prácticos, los estudiantes identificarán cómo los sitios web actuales utilizan tecnologías de sindicación para mejorar la accesibilidad y actualización de contenidos. Finalmente, mediante un ejercicio práctico, se desarrollará una página web sencilla, proporcionando a los estudiantes una experiencia directa en el uso de HTML y CSS, fortaleciendo así su capacidad para crear interfaces web efectivas. Esta sesión sentará las bases para proyectos futuros, donde los estudiantes aplicarán estos conocimientos en la resolución de problemas reales, potenciando sus habilidades de trabajo en equipo y comunicación.', '2025-12-12 13:36:20'),
(146, 47, 2, 'Creación Colaborativa de Soluciones Web con HTML y CSS', '• Identificar las características fundamentales de los lenguajes de marcado HTML y CSS, reconociendo su importancia en la estructura y presentación de sitios web\n• Aplicar técnicas avanzadas de HTML y CSS para desarrollar interfaces web que sean funcionales y estéticamente coherentes\n• Desarrollar habilidades de trabajo en equipo, asignando roles y responsabilidades para optimizar el proceso de diseño colaborativo\n• Mejorar la capacidad de comunicación efectiva dentro de equipos multidisciplinarios, asegurando la claridad y coherencia en la toma de decisiones\n• Evaluar el diseño y desarrollo de proyectos web a través de una reflexión crítica, identificando áreas de mejora y aprendizajes adquiridos\n• Integrar prácticas de documentación y validación de código para asegurar la calidad y cumplimiento de estándares web', 'Durante esta sesión, los estudiantes se embarcarán en la creación de un proyecto web colaborativo, utilizando lenguajes de marcado como HTML y CSS para construir sitios web que sean tanto funcionales como visualmente atractivos. Se formarán equipos donde cada miembro asumirá roles específicos, fomentando una distribución equitativa de tareas y una comunicación clara. Los estudiantes establecerán un plan de acción que aborde un problema del mundo real, definiendo objetivos claros para el proyecto y planificando la estructura del sitio web. A medida que implementen las hojas de estilo, enfrentarán desafíos de diseño que requerirán soluciones creativas y colaboración efectiva, simulando un entorno profesional real. Además, se promoverá la reflexión crítica sobre el proceso de desarrollo a través de evaluaciones por pares y autoevaluaciones, lo que fortalecerá su pensamiento crítico y habilidades metacognitivas. Esta experiencia práctica no solo reforzará su comprensión técnica, sino que también potenciará competencias transversales esenciales para su futuro profesional en el dinámico campo de la tecnología web.', '2025-12-12 13:36:20'),
(147, 54, 1, 'Introducción a la Sindicación de Contenidos y XML', '• Comprender los conceptos básicos de sindicación de contenidos\n• Identificar las tecnologías subyacentes en XML\n• Reconocer los beneficios de la sindicación de contenidos', 'En esta sesión, los estudiantes serán introducidos a los conceptos fundamentales de la sindicación de contenidos y los documentos XML. Se abordarán las tecnologías subyacentes y se discutirán las ventajas de su aplicación en diversos contextos.\n\nActividades:\n1. Lectura introductoria sobre sindicación de contenidos\n2. Discusión grupal sobre casos de uso de XML\n3. Exposición interactiva sobre tecnologías de sindicación', '2025-12-12 17:33:18'),
(148, 54, 2, 'Definición y Aplicación de Tecnologías de Sindicación', '• Analizar los ámbitos de aplicación de la sindicación de contenidos\n• Explorar herramientas para la creación de canales de sindicación\n• Describir el proceso de validación de documentos XML', 'Los estudiantes explorarán diversas herramientas y aplicaciones de la sindicación de contenidos, con un enfoque especial en la creación y validación de canales utilizando documentos XML. Se discutirán ejemplos prácticos y se realizarán ejercicios de validación.\n\nActividades:\n1. Taller de creación de un canal de sindicación\n2. Ejercicio práctico de validación XML\n3. Debate sobre los ámbitos de aplicación de la tecnología', '2025-12-12 17:33:18'),
(149, 54, 3, 'Desarrollo de Soluciones de Sindicación de Contenidos', '• Desarrollar una solución completa de sindicación de contenidos\n• Aplicar herramientas de agregación y directorios de canales\n• Implementar mecanismos de seguridad y privacidad', 'Esta sesión se centrará en el desarrollo de una solución completa de sindicación de contenidos, aplicando herramientas de agregación y asegurando la seguridad y privacidad de la información. Los estudiantes trabajarán en equipos para resolver un caso práctico.\n\nActividades:\n1. Desarrollo en equipos de una solución de sindicación\n2. Uso de agregadores y directorios de canales\n3. Implementación de medidas de seguridad y privacidad', '2025-12-12 17:33:18'),
(150, 54, 4, 'Presentación y Evaluación de Proyectos de Sindicación', '• Presentar proyectos de sindicación desarrollados\n• Evaluar el proceso y resultados mediante rúbricas\n• Reflexionar sobre el aprendizaje y los retos enfrentados', 'En la sesión final, los estudiantes presentarán sus proyectos de sindicación de contenidos. Se llevará a cabo una evaluación formativa utilizando rúbricas, y se promoverá una reflexión sobre el proceso de aprendizaje y los desafíos superados.\n\nActividades:\n1. Presentación de proyectos por equipos\n2. Evaluación con rúbricas claras\n3. Reflexión grupal sobre el proceso de aprendizaje', '2025-12-12 17:33:18'),
(154, 56, 1, 'Explorando la Esencia de los Lenguajes de Marcado en la Gestión de Información', '• Identificar las características y aplicaciones clave de los lenguajes de marcado en la gestión de información\n• Analizar la estructura y sintaxis de XML y HTML, comprendiendo su relevancia en entornos empresariales\n• Evaluar las ventajas de utilizar lenguajes de marcado para la transmisión y almacenamiento de datos', 'En esta sesión, los estudiantes se sumergirán en el universo de los lenguajes de marcado, fundamentales para optimizar la gestión de sistemas de información. Comenzaremos con una discusión interactiva que permitirá a los estudiantes identificar las funciones y beneficios de XML y HTML en contextos empresariales, como la banca y la salud. A través de un análisis detallado de casos de estudio, los alumnos explorarán cómo estos lenguajes facilitan la transmisión y almacenamiento de información, asegurando la integridad y accesibilidad de los datos. Se integrarán metodologías activas como el Aprendizaje Basado en Proyectos, donde los estudiantes aplicarán el conocimiento adquirido para resolver problemas reales, desarrollando así competencias técnicas y transversales. La sesión culminará con una reflexión grupal sobre la importancia de los lenguajes de marcado en la era digital, fomentando un pensamiento crítico sobre la gestión ética de la información.', '2025-12-16 15:14:18'),
(155, 56, 2, 'Estructura Básica de XML', '• Identificar la estructura básica de un documento XML\n• Crear un documento XML simple', 'Los estudiantes aprenderán a identificar y crear la estructura básica de un documento XML, con énfasis en las etiquetas y atributos.\n\nActividades:\n1. Ejercicio de creación de un documento XML\n2. Identificación de elementos en XML', '2025-12-16 15:14:18'),
(156, 56, 3, 'Estructura Básica de HTML', '• Comprender la estructura básica de un documento HTML\n• Crear una página web sencilla usando HTML', 'En esta sesión, los estudiantes explorarán los elementos fundamentales de HTML y desarrollarán una página web básica.\n\nActividades:\n1. Creación de una página web básica\n2. Exploración de etiquetas HTML', '2025-12-16 15:14:18'),
(157, 56, 4, 'XML y HTML en la Web', '• Analizar cómo interactúan XML y HTML en entornos web\n• Evaluar casos de uso integrados', 'Esta sesión se centrará en la interacción entre XML y HTML en aplicaciones web, analizando cómo se complementan para mejorar la gestión de datos.\n\nActividades:\n1. Estudio de casos de integración web\n2. Discusión sobre ventajas y desventajas', '2025-12-16 15:14:18'),
(158, 56, 5, 'Aplicaciones Prácticas en la Industria Bancaria', '• Identificar aplicaciones de XML y HTML en la banca\n• Analizar casos de estudio del sector bancario', 'Los estudiantes explorarán aplicaciones prácticas de lenguajes de marcado en el sector bancario, comprendiendo su uso en la transmisión de datos financieros.\n\nActividades:\n1. Análisis de sistemas bancarios basados en XML\n2. Debate sobre eficiencia en la banca', '2025-12-16 15:14:18'),
(159, 56, 6, 'Aplicaciones Prácticas en el Sector Salud', '• Explorar aplicaciones de XML y HTML en el sector salud\n• Evaluar el impacto en la gestión de datos médicos', 'Esta sesión aborda cómo los lenguajes de marcado se emplean en la salud para gestionar datos clínicos, enfatizando en la privacidad y seguridad de la información.\n\nActividades:\n1. Estudio de sistemas de salud basados en XML\n2. Discusión sobre privacidad de datos', '2025-12-16 15:14:18'),
(160, 56, 7, 'Desarrollo de Proyectos Colaborativos', '• Diseñar proyectos colaborativos utilizando XML y HTML\n• Implementar prácticas de trabajo en equipo efectivas', 'En esta sesión, los estudiantes trabajarán en equipos para diseñar proyectos que integren XML y HTML, aplicando técnicas de colaboración y gestión de proyectos.\n\nActividades:\n1. Formación de equipos para proyectos\n2. Planificación de proyectos colaborativos', '2025-12-16 15:14:18'),
(161, 56, 8, 'Implementación de Proyectos Web', '• Desarrollar aplicaciones web utilizando XML y HTML\n• Aplicar conocimientos teóricos en contextos prácticos', 'Los estudiantes implementarán sus proyectos colaborativos, desarrollando aplicaciones web funcionales que demuestren su comprensión de XML y HTML.\n\nActividades:\n1. Implementación de proyectos\n2. Pruebas y ajustes de aplicaciones web', '2025-12-16 15:14:18'),
(162, 56, 9, 'Evaluación de Proyectos y Retroalimentación', '• Evaluar el desempeño de los proyectos desarrollados\n• Proporcionar y recibir retroalimentación constructiva', 'Esta sesión se centra en la evaluación de los proyectos completados, con un enfoque en la retroalimentación entre pares y el análisis crítico de los resultados.\n\nActividades:\n1. Presentación de proyectos\n2. Sesión de retroalimentación entre pares', '2025-12-16 15:14:18'),
(163, 56, 10, 'Reflexión Final y Ética en la Gestión de Información', '• Reflexionar sobre el proceso de aprendizaje\n• Analizar la dimensión ética en la gestión de datos', 'En la sesión final, los estudiantes reflexionarán sobre su aprendizaje y discutirán la importancia de la ética en la gestión de información, con un enfoque en la privacidad de los datos.\n\nActividades:\n1. Reflexión grupal sobre el aprendizaje\n2. Discusión sobre ética y privacidad de datos', '2025-12-16 15:14:18');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_CE`
--

CREATE TABLE `SESION_CE` (
  `id_sesion_ce` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_ce` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_CE`
--

INSERT INTO `SESION_CE` (`id_sesion_ce`, `id_sesion`, `id_ce`) VALUES
(191, 140, 100),
(192, 140, 101),
(193, 140, 102),
(194, 140, 103),
(195, 140, 104),
(196, 140, 105),
(197, 140, 106),
(198, 140, 107),
(199, 140, 108),
(200, 140, 109),
(201, 140, 110),
(202, 140, 111),
(203, 140, 112),
(204, 140, 113),
(205, 140, 114),
(206, 141, 100),
(207, 141, 101),
(208, 141, 102),
(209, 141, 103),
(210, 141, 104),
(211, 141, 105),
(212, 141, 106),
(213, 141, 107),
(214, 141, 108),
(215, 141, 109),
(216, 141, 110),
(217, 141, 111),
(218, 141, 112),
(219, 141, 113),
(220, 141, 114),
(245, 143, 91),
(248, 143, 94),
(255, 143, 101),
(256, 143, 102),
(260, 143, 106),
(261, 143, 107),
(264, 143, 110),
(265, 143, 111),
(266, 143, 112),
(267, 143, 113),
(269, 144, 91),
(270, 144, 92),
(271, 144, 93),
(272, 144, 94),
(273, 144, 95),
(274, 144, 96),
(275, 144, 97),
(276, 144, 98),
(277, 144, 99),
(278, 144, 100),
(279, 144, 101),
(280, 144, 102),
(281, 144, 103),
(282, 144, 104),
(283, 144, 105),
(284, 144, 106),
(285, 144, 107),
(286, 144, 108),
(287, 144, 109),
(288, 144, 110),
(289, 144, 111),
(290, 144, 112),
(291, 144, 113),
(292, 144, 114),
(293, 145, 91),
(294, 145, 92),
(295, 145, 106),
(296, 145, 107),
(297, 146, 91),
(298, 146, 92),
(299, 146, 106),
(300, 146, 107),
(343, 154, 91),
(344, 154, 92),
(345, 154, 93),
(346, 154, 94),
(347, 154, 95),
(348, 154, 96),
(349, 154, 97),
(350, 154, 98),
(351, 154, 99),
(335, 154, 100),
(336, 154, 101),
(337, 154, 102),
(338, 154, 103),
(339, 154, 104),
(340, 154, 105),
(341, 154, 106),
(342, 154, 107);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_COMPETENCIA`
--

CREATE TABLE `SESION_COMPETENCIA` (
  `id_sesion_competencia` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_competencia` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_COMPETENCIA`
--

INSERT INTO `SESION_COMPETENCIA` (`id_sesion_competencia`, `id_sesion`, `id_competencia`) VALUES
(33, 140, 34),
(34, 140, 38),
(35, 140, 39),
(36, 140, 44),
(37, 141, 34),
(38, 141, 38),
(39, 141, 39),
(40, 141, 44),
(42, 143, 32),
(43, 143, 34),
(44, 144, 32),
(45, 144, 34),
(46, 145, 34),
(47, 146, 34),
(50, 154, 34);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_CONTENIDO`
--

CREATE TABLE `SESION_CONTENIDO` (
  `id_sesion_contenido` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_elemento` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_CONTENIDO`
--

INSERT INTO `SESION_CONTENIDO` (`id_sesion_contenido`, `id_sesion`, `id_elemento`) VALUES
(170, 140, 415),
(175, 140, 418),
(171, 140, 421),
(172, 140, 422),
(173, 140, 423),
(176, 140, 424),
(174, 140, 425),
(177, 140, 430),
(178, 140, 432),
(179, 141, 415),
(184, 141, 418),
(180, 141, 421),
(181, 141, 422),
(182, 141, 423),
(185, 141, 424),
(183, 141, 425),
(186, 141, 430),
(187, 141, 432),
(195, 143, 415),
(196, 143, 416),
(197, 143, 419),
(198, 143, 420),
(199, 143, 421),
(200, 143, 422),
(201, 143, 423),
(202, 143, 425),
(203, 143, 430),
(204, 143, 434),
(205, 144, 415),
(206, 144, 416),
(207, 144, 419),
(208, 144, 420),
(209, 144, 421),
(210, 144, 422),
(211, 144, 423),
(212, 144, 425),
(213, 144, 430),
(214, 144, 434),
(215, 145, 415),
(216, 145, 416),
(217, 145, 419),
(218, 145, 420),
(219, 145, 421),
(220, 145, 422),
(221, 145, 423),
(222, 145, 425),
(223, 145, 430),
(224, 145, 432),
(225, 146, 415),
(226, 146, 416),
(227, 146, 419),
(228, 146, 420),
(229, 146, 421),
(230, 146, 422),
(231, 146, 423),
(232, 146, 425),
(233, 146, 430),
(234, 146, 432),
(251, 154, 415),
(252, 154, 416),
(253, 154, 419),
(254, 154, 420),
(255, 154, 421),
(256, 154, 422),
(257, 154, 423),
(258, 154, 425);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_METODOLOGIA`
--

CREATE TABLE `SESION_METODOLOGIA` (
  `id_sesion_metodologia` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_metodologia` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_METODOLOGIA`
--

INSERT INTO `SESION_METODOLOGIA` (`id_sesion_metodologia`, `id_sesion`, `id_metodologia`) VALUES
(17, 140, 4),
(18, 141, 4),
(22, 143, 10),
(23, 144, 10),
(24, 145, 1),
(25, 146, 1),
(30, 154, 1),
(29, 154, 2),
(28, 154, 15);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_OBJETIVO`
--

CREATE TABLE `SESION_OBJETIVO` (
  `id_sesion_objetivo` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_objetivo_general` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_OBJETIVO`
--

INSERT INTO `SESION_OBJETIVO` (`id_sesion_objetivo`, `id_sesion`, `id_objetivo_general`) VALUES
(33, 140, 29),
(34, 140, 34),
(35, 140, 39),
(36, 141, 29),
(37, 141, 34),
(38, 141, 39),
(40, 143, 26),
(41, 143, 29),
(42, 144, 26),
(43, 144, 29),
(44, 145, 29),
(45, 146, 29),
(48, 154, 29);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_ODS_META`
--

CREATE TABLE `SESION_ODS_META` (
  `id_sesion_ods_meta` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_meta` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_ODS_META`
--

INSERT INTO `SESION_ODS_META` (`id_sesion_ods_meta`, `id_sesion`, `id_meta`) VALUES
(177, 140, 16),
(178, 140, 17),
(179, 140, 18),
(180, 140, 19),
(181, 140, 20),
(182, 140, 21),
(183, 140, 22),
(184, 140, 23),
(185, 140, 24),
(186, 140, 25),
(187, 140, 26),
(188, 140, 27),
(189, 140, 28),
(190, 141, 16),
(191, 141, 17),
(192, 141, 18),
(193, 141, 19),
(194, 141, 20),
(195, 141, 21),
(196, 141, 22),
(197, 141, 23),
(198, 141, 24),
(199, 141, 25),
(200, 141, 26),
(201, 141, 27),
(202, 141, 28),
(211, 143, 1),
(212, 143, 2),
(213, 143, 3),
(214, 143, 4),
(215, 143, 5),
(216, 143, 6),
(217, 143, 7),
(218, 144, 1),
(219, 144, 2),
(220, 144, 3),
(221, 144, 4),
(222, 144, 5),
(223, 144, 6),
(224, 144, 7),
(226, 145, 8),
(227, 145, 9),
(228, 145, 10),
(229, 145, 11),
(230, 145, 12),
(231, 145, 13),
(232, 145, 14),
(233, 145, 15),
(234, 146, 8),
(235, 146, 9),
(236, 146, 10),
(237, 146, 11),
(238, 146, 12),
(239, 146, 13),
(240, 146, 14),
(241, 146, 15),
(258, 154, 1),
(259, 154, 2),
(260, 154, 3),
(261, 154, 4),
(262, 154, 5),
(263, 154, 6),
(264, 154, 7);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_RETO`
--

CREATE TABLE `SESION_RETO` (
  `id_sesion_reto` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_reto` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_RETO`
--

INSERT INTO `SESION_RETO` (`id_sesion_reto`, `id_sesion`, `id_reto`) VALUES
(20, 140, 2),
(21, 141, 2),
(23, 143, 2),
(24, 144, 2),
(26, 145, 2),
(27, 146, 2),
(30, 154, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SESION_SOFTSKILLS`
--

CREATE TABLE `SESION_SOFTSKILLS` (
  `id_sesion_softskills` int(11) NOT NULL,
  `id_sesion` int(11) NOT NULL,
  `id_softskills_items` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SESION_SOFTSKILLS`
--

INSERT INTO `SESION_SOFTSKILLS` (`id_sesion_softskills`, `id_sesion`, `id_softskills_items`) VALUES
(48, 140, 5),
(51, 140, 6),
(50, 140, 7),
(49, 140, 8),
(52, 141, 5),
(55, 141, 6),
(54, 141, 7),
(53, 141, 8),
(85, 143, 5),
(88, 143, 6),
(87, 143, 7),
(86, 143, 8),
(64, 144, 1),
(67, 144, 2),
(66, 144, 3),
(65, 144, 4),
(69, 145, 1),
(70, 145, 4),
(71, 146, 1),
(72, 146, 4),
(81, 154, 5),
(84, 154, 6),
(83, 154, 7),
(82, 154, 8);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SITUACION_APRENDIZAJE`
--

CREATE TABLE `SITUACION_APRENDIZAJE` (
  `id_sda` int(11) NOT NULL,
  `id_modulo` int(11) NOT NULL,
  `id_docente` int(11) NOT NULL,
  `sda_numero` int(11) DEFAULT NULL,
  `sda_titulo` varchar(300) NOT NULL,
  `sda_objetivos` text DEFAULT NULL,
  `sda_descripcion` text DEFAULT NULL,
  `sda_contexto_justificacion` text DEFAULT NULL,
  `sda_contexto_vida_cotidiana` text DEFAULT NULL,
  `sda_centro_interes` text DEFAULT NULL,
  `sda_reto_desafio` varchar(500) DEFAULT NULL,
  `sda_producto_final` varchar(300) DEFAULT NULL,
  `sda_temporalizacion` varchar(50) DEFAULT NULL,
  `sda_activacion_conocimientos_previos` text DEFAULT NULL,
  `sda_fecha_creacion` timestamp NULL DEFAULT current_timestamp(),
  `sda_fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Volcado de datos para la tabla `SITUACION_APRENDIZAJE`
--

INSERT INTO `SITUACION_APRENDIZAJE` (`id_sda`, `id_modulo`, `id_docente`, `sda_numero`, `sda_titulo`, `sda_objetivos`, `sda_descripcion`, `sda_contexto_justificacion`, `sda_contexto_vida_cotidiana`, `sda_centro_interes`, `sda_reto_desafio`, `sda_producto_final`, `sda_temporalizacion`, `sda_activacion_conocimientos_previos`, `sda_fecha_creacion`, `sda_fecha_actualizacion`) VALUES
(47, 30, 11, 1, 'Construcción de un sitio web para la formación de habilidades digitales', '• Identificar las características generales de los lenguajes de marcas\n• Reconocer las ventajas de los lenguajes de marcas en el tratamiento de la información\n• Aplicar lenguajes de marcas para la transmisión de información a través de la Web\n• Identificar las ventajas que aportan las hojas de estilo en el diseño web\n• Aplicar hojas de estilo para mejorar la presentación de documentos web\n• Desarrollar documentos XML bien formados utilizando estructuras y sintaxis adecuadas\n• Utilizar herramientas de validación para asegurar la calidad del código\n• Desarrollar interfaces web utilizando HTML y CSS, siguiendo un manual de estilo', 'En esta Situación de Aprendizaje, los estudiantes se adentrarán en el mundo de la gestión y explotación de sistemas de información, con un enfoque particular en los lenguajes de marcado y las tecnologías de sindicación de contenidos. A través de un proyecto final, se les invitará a colaborar en equipos para desarrollar un sitio web o una aplicación que aborde un problema real, integrando lenguajes de marca como HTML y CSS, y tecnologías de sindicación. Este proyecto interdisciplinar buscará no solo aplicar conocimientos técnicos, sino también potenciar competencias transversales como el trabajo en equipo, la resolución de problemas y la comunicación efectiva. Se ofrecerán recursos en línea para que los estudiantes estudien la teoría en casa, permitiendo que las clases sean un espacio para la práctica y el intercambio de ideas. A través de metodologías como la gamificación, se motivará la participación activa y el compromiso, fomentando un ambiente de competencia sana y aprendizaje continuo. La evaluación se realizará mediante reflexiones en diarios de aprendizaje y evaluaciones por pares, reforzando así el pensamiento crítico y las habilidades metacognitivas, preparando a los futuros profesionales para enfrentar los desafíos tecnológicos y sociales del entorno laboral actual.', 'Esta Situación de Aprendizaje es relevante porque proporciona a los estudiantes las habilidades esenciales para gestionar y explotar sistemas de información mediante el uso de lenguajes de marcado, una competencia clave en el desarrollo de aplicaciones web. La integración de estas tecnologías es fundamental para la publicación y difusión de información en la era digital.', 'El conocimiento y las habilidades adquiridas en esta SdA son aplicables a la vida real de los estudiantes, ya que los lenguajes de marcado y las tecnologías de sindicación de contenidos son herramientas comunes en el ámbito laboral del desarrollo web. La capacidad de crear y gestionar contenido web es una habilidad demandada en múltiples sectores, lo que amplía las oportunidades profesionales de los estudiantes.', 'El tema principal que captará la atención de los estudiantes es la creación de soluciones web prácticas y funcionales, utilizando HTML, CSS y tecnologías de sindicación de contenidos. Este enfoque práctico y orientado a proyectos despierta el interés al conectar directamente con el desarrollo de aplicaciones web reales.', 'Desarrollar una aplicación web que integre lenguajes de marcado y tecnologías de sindicación para resolver un problema real.', 'Un sitio web o aplicación funcional que aborda un problema real mediante el uso de lenguajes de marcado y tecnologías de sindicación.', '1º trimestre', NULL, '2025-12-07 12:13:48', '2025-12-12 15:47:33'),
(51, 30, 11, 2, 'Lenguajes de Marcas para la Gestión de Información Web', '• Utilizar lenguajes de marcas para transmitir información a través de la Web\n• Analizar la estructura de documentos HTML e identificar sus elementos\n• Comparar las diferencias entre HTML y XHTML y su aplicación en sistemas de gestión de información\n• Emplear herramientas digitales para crear y validar documentos Web\n• Aplicar hojas de estilo para mejorar la presentación de la información en la Web', 'Esta Situación de Aprendizaje se centra en la utilización y gestión de lenguajes de marcado para la transmisión y publicación de información a través de la Web. Los estudiantes serán guiados para comprender la importancia de los lenguajes de marcado, como HTML y XHTML, en la estructuración y presentación de información en entornos empresariales. Se abordará el análisis detallado de la estructura de los documentos HTML, identificando y interpretando sus secciones, etiquetas y atributos fundamentales. Asimismo, se enfatizará en las diferencias y similitudes entre HTML y XHTML, destacando la relevancia de este último en los sistemas de gestión de información. Los alumnos utilizarán herramientas digitales para la creación de documentos Web, explorando cómo las hojas de estilo aportan eficiencia y estética en la presentación de la información. Esta SdA desafía a los estudiantes a aplicar los conocimientos adquiridos para diseñar soluciones innovadoras en la gestión y publicación de datos, promoviendo el desarrollo de competencias críticas para su futura inserción laboral en áreas de gestión de sistemas de información.', 'Esta Situación de Aprendizaje es crucial para que los estudiantes adquieran competencias esenciales en el uso de lenguajes de marcado, fundamentales para la gestión y transmisión de información en entornos web. Al entender y manejar herramientas de edición y hojas de estilo, los alumnos estarán mejor preparados para enfrentar desafíos en la industria de desarrollo de aplicaciones web, mejorando así su empleabilidad.', 'Los lenguajes de marcado como HTML y XHTML son omnipresentes en la vida diaria de cualquier usuario de internet. Desde la creación de páginas web personales hasta la gestión de información en grandes corporaciones, el conocimiento de estas tecnologías es esencial para cualquier desarrollador web. Los estudiantes verán cómo estas habilidades se aplican en situaciones reales, desde la personalización de blogs hasta el desarrollo de portales empresariales.', 'El principal interés de esta SdA se centra en el dominio de los lenguajes de marcado y su aplicación práctica en la creación y gestión de contenidos web, captando la atención de los estudiantes interesados en el diseño y desarrollo de aplicaciones web efectivas y estéticamente atractivas.', 'Diseñar una página web funcional que utilice HTML, XHTML y hojas de estilo para gestionar y presentar información de manera eficiente.', 'Una página web diseñada y funcional que demuestre el uso efectivo de lenguajes de marcado y hojas de estilo.', '1º trimestre', NULL, '2025-12-08 04:23:12', '2026-01-19 04:57:26'),
(53, 30, 11, 1, 'Dominando los Lenguajes de Marcado para la Web', '• Identificar las características generales de los lenguajes de marcado como HTML y XML\n• Analizar la estructura de documentos HTML e identificar sus secciones\n• Aplicar hojas de estilo para mejorar la presentación de documentos web\n• Generar y validar canales de contenidos utilizando tecnologías de sindicación\n• Comprobar la funcionalidad y el acceso a los canales de contenidos', 'Esta Situación de Aprendizaje se centra en la exploración y aplicación práctica de lenguajes de marcado esenciales para la gestión y transmisión de información en entornos digitales. Los estudiantes se sumergirán en el análisis de fragmentos de código, identificando características y ventajas de los lenguajes de marcado, con especial énfasis en XML y HTML. El reto consiste en desarrollar competencias para crear documentos bien formados, explorar la estructura de documentos web, y aplicar herramientas y hojas de estilo para mejorar la presentación e interoperabilidad de la información. Además, se profundizará en la sindicación de contenidos, permitiendo a los estudiantes generar canales eficaces para la difusión de información, aprovechando tecnologías actuales. Este enfoque integrador busca no solo el reconocimiento teórico, sino también la habilidad práctica en el manejo de estas tecnologías, preparando a los estudiantes para enfrentar desafíos reales en la gestión de sistemas de información empresariales.', 'Esta Situación de Aprendizaje es relevante porque dota a los estudiantes de habilidades esenciales para la gestión y transmisión de información en el ámbito digital, utilizando lenguajes de marcado fundamentales como HTML y XML. Estas competencias son cruciales para enfrentar los retos actuales en la gestión de sistemas de información empresariales.', 'La capacidad de utilizar lenguajes de marcado y tecnologías de sindicación tiene aplicaciones directas en la vida cotidiana de los estudiantes, ya que estas herramientas son fundamentales para la creación y gestión de contenido web. Esta SdA les prepara para desarrollar soluciones prácticas y efectivas en la publicación y difusión de información digital.', 'El tema principal que captará la atención de los estudiantes es la creación y personalización de documentos web mediante lenguajes de marcado y la mejora de su presentación con hojas de estilo, un área de interés clave para cualquier desarrollador web.', 'Desarrollar competencias para crear y gestionar eficazmente documentos web bien formados y canales de contenido.', 'Un conjunto de documentos HTML y XML bien estructurados y personalizados, junto con canales de contenido validados para la sindicación de información.', '1º trimestre', NULL, '2025-12-10 06:06:17', '2026-04-03 12:07:54'),
(54, 30, 11, NULL, 'Gestión Eficaz de Contenidos y Documentos XML', NULL, 'En esta Situación de Aprendizaje, los estudiantes se enfrentarán al desafío de gestionar y explotar sistemas de información, centrándose en la creación y validación de canales de contenidos utilizando tecnologías de sindicación y documentos XML. A través de un enfoque práctico y colaborativo, se les guiará para identificar las ventajas de la sindicación de contenidos, definir sus ámbitos de aplicación y analizar las tecnologías subyacentes. Los estudiantes trabajarán en equipos para desarrollar una solución completa de sindicación de contenidos para un caso real o simulado, asegurando la funcionalidad y el acceso mediante el uso de agregadores y directorios de canales. Paralelamente, se establecerán mecanismos de validación para documentos XML, explorando la necesidad de describir la información y sus reglas, y utilizando herramientas específicas para la elaboración, validación y documentación de estos documentos. Este proceso se enriquecerá con la integración de competencias digitales relacionadas con la seguridad y privacidad de la información, así como con el desarrollo de habilidades de comunicación a través de la presentación de proyectos. Se implementará una metodología de Aprendizaje Basado en Problemas, fomentando el pensamiento crítico mediante estudios de caso y talleres prácticos. La evaluación será continua y formativa, utilizando rúbricas claras y solicitando a los estudiantes la creación de un portafolio digital que documente su aprendizaje, retos y soluciones propuestas, promoviendo así una reflexión profunda y autónoma sobre su proceso educativo.', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-12-12 16:22:36', '2026-01-18 07:43:58'),
(56, 30, 11, NULL, 'Dominando Lenguajes de Marcas en la Web', NULL, 'En esta Situación de Aprendizaje (SdA), los estudiantes se adentrarán en el mundo de los lenguajes de marcado, fundamentales para la gestión y explotación de sistemas de información. El contexto se centra en la importancia de estos lenguajes en la transmisión y almacenamiento eficiente de datos en entornos empresariales y web. A través de un enfoque pedagógico que integra tanto competencias técnicas como transversales, los alumnos participarán en proyectos colaborativos para desarrollar aplicaciones web que utilicen XML y HTML. Además, se incorporarán estudios de caso de industrias como la banca y la salud para ilustrar aplicaciones prácticas. Metodologías como el Aprendizaje Basado en Proyectos (ABP) y el Aula Invertida permitirán que los estudiantes apliquen sus conocimientos teóricos en contextos reales, mientras que evaluaciones como portafolios digitales y retroalimentación entre pares fomentarán el pensamiento crítico y la autoevaluación. Esta experiencia educativa no solo fortalecerá sus habilidades técnicas, sino que también sensibilizará sobre la dimensión ética de la gestión de información y la privacidad de los datos.', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-12-16 14:13:01', '2025-12-16 14:22:23'),
(57, 30, 11, NULL, 'XML: Desvelando el Lenguaje de la Información', NULL, 'En esta Situación de Aprendizaje, los estudiantes se embarcarán en un viaje para dominar el arte de gestionar y validar documentos XML, un componente esencial en la gestión y explotación de sistemas de información. A través de un enfoque práctico y exploratorio, los alumnos aprenderán a describir y estructurar la información contenida en documentos XML, utilizando tecnologías avanzadas para definir su sintaxis y estructura. El reto principal será desarrollar mecanismos de validación efectivos que aseguren la integridad y coherencia de los datos transmitidos. Se fomentará la creatividad y el pensamiento crítico mediante la creación y documentación de descripciones XML, mientras se emplean herramientas específicas para su validación. Este viaje no solo potenciará las competencias técnicas de los estudiantes, sino que también les permitirá entender la importancia de adaptar la información a las tecnologías actuales, preparando así el camino para su futura inserción en el mundo profesional, donde la gestión de la información es clave para el éxito empresarial.', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-01-27 11:35:50', '2026-01-27 11:35:50'),
(58, 30, 11, NULL, 'Domina los Lenguajes de Marcas para la Gestión de Información', NULL, 'En esta Situación de Aprendizaje, los estudiantes se embarcarán en una travesía educativa centrada en el reconocimiento y aplicación de lenguajes de marcas, fundamentales para la gestión y explotación de sistemas de información. A través de un enfoque teórico-práctico, los participantes explorarán las características generales de estos lenguajes, analizando fragmentos de código para interpretar su estructura y utilidad. El módulo profundiza en el lenguaje XML, permitiendo que los estudiantes identifiquen su estructura y reglas sintácticas, comprendiendo la importancia de crear documentos bien formados para garantizar un procesamiento eficiente. Los alumnos clasificarán distintos lenguajes de marcas, descubriendo sus ventajas y ámbitos de aplicación en el tratamiento de la información. Además, se analizará el uso de espacios de nombres y su impacto en la organización de la información. Esta experiencia educativa se orienta a capacitar a los estudiantes para enfrentar los retos actuales en la publicación y difusión de información mediante tecnologías web y sistemas empresariales, preparándolos para contribuir eficazmente en entornos profesionales centrados en la gestión de información.', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-03-16 05:49:03', '2026-03-16 05:49:03');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SOFTSKILLS_ITEMS`
--

CREATE TABLE `SOFTSKILLS_ITEMS` (
  `id_softskills_items` int(11) NOT NULL,
  `id_categoria` int(11) NOT NULL,
  `sk_item_titulo` varchar(300) NOT NULL,
  `sk_item_descripcion` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `SOFTSKILLS_ITEMS`
--

INSERT INTO `SOFTSKILLS_ITEMS` (`id_softskills_items`, `id_categoria`, `sk_item_titulo`, `sk_item_descripcion`) VALUES
(1, 1, 'Atención y participación', 'Estar atento en las explicaciones, con interés al aprendizaje y es participativo'),
(2, 1, 'Interés en el trabajo', 'Demuestra interés en lo que se está trabajando (postura, mirada, presentación de las actividades, etc)'),
(3, 1, 'Gestión de discrepancias', 'Ante una discrepancia con los compañeros de clase, sabe defender sus intereses sin gritar, escuchando lo que dicen los compañeros, y asume las correcciones del docente como una oportunidad de aprendizaje'),
(4, 1, 'Control de impulsividad', 'Controla la impulsividad y evita comentarios inapropiados, dentro y fuera del aula'),
(5, 2, 'Gestión eficaz del tiempo', 'Gestiona el tiempo eficazmente en el aula'),
(6, 2, 'Uso de herramientas de gestión', 'Utiliza herramientas y técnicas de gestión del tiempo, como agendas o listas de tareas'),
(7, 2, 'Priorización de tareas', 'Prioriza las tareas y actividades en función de la importancia y urgencia'),
(8, 2, 'Organización y planificación', 'Contribuye a la organización y planificación de las actividades del equipo asegurándose que se cumplan los plazos y se alcancen los objetivos establecidos'),
(9, 3, 'Uso profesional del correo', 'Dispone de un correo electrónico corporativo y permanece atento al mismo, con firma, logotipo y fotografía. Haciendo un uso profesional'),
(10, 3, 'Respeto de turnos de palabra', 'Respeta y solicita los turnos de palabra en cualquier conversación de manera asertiva'),
(11, 3, 'Comunicación efectiva', 'Demuestra una actitud de escucha y se comunica de forma clara y eficaz, siendo respetuoso con sus compañeros'),
(12, 3, 'Dominio de la comunicación', 'Domina la comunicación oral, escrita u oratoria'),
(13, 4, 'Participación proactiva', 'Participa de manera proactiva en las actividades de equipo, asumiendo responsabilidades y cumpliendo con las tareas asignadas. Comprometido con los objetivos de equipo y trabaja para alcanzarlos'),
(14, 4, 'Liderazgo y colaboración', 'Está dispuesto a asumir roles de liderazgo cuando es necesario y a colaborar con otros líderes dentro del equipo'),
(15, 4, 'Respeto y consideración', 'Consideración y respeto hacia otros compañeros del equipo, reconociendo sus habilidades, experiencias y perspectivas. Incluyendo diferencias culturales o de género'),
(16, 4, 'Gestión de conflictos', 'Sabe gestionar conflictos y desacuerdos de una manera constructiva'),
(17, 5, 'Resolución de problemas', 'Muestra anticipación a posibles problemas resolviéndolos de manera eficiente'),
(18, 5, 'Toma de decisiones autónoma', 'Toma decisiones de manera autónoma y efectiva, mostrando un juicio y una capacidad excepcional para enfrentar desafíos complejos sin necesidad de una orientación adicional'),
(19, 5, 'Gestión de responsabilidades', 'Muestra habilidad para organizar y gestionar el tiempo de manera eficiente, capacidad para equilibrar múltiples responsabilidades de manera efectiva y cumplir con los plazos de entrega'),
(20, 5, 'Autoevaluación y mejora continua', 'Muestra habilidad para autoevaluarse e identificar áreas de mejora personal, siendo proactivo y constante para crear oportunidades de crecer, desarrollarse y alcanzar su máximo potencial'),
(21, 6, 'Actitud ante cambios', 'Se enfrenta a cambios con una actitud abierta y positiva'),
(22, 6, 'Ajuste de planes', 'Es capaz de ajustar planes, prioridades y enfoque en respuesta a nuevas circunstancias o información'),
(23, 6, 'Creatividad', 'Es capaz de encontrar soluciones innovadoras y pensar de manera original en situaciones cambiantes o desafiantes'),
(24, 6, 'Gestión del estrés', 'Capacidad para mantener la calma y la eficacia en situaciones de alta presión o estrés y es capaz de manejarlo de manera adecuada');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `ACTIVIDAD`
--
ALTER TABLE `ACTIVIDAD`
  ADD PRIMARY KEY (`id_actividad`),
  ADD KEY `fk_actividad_sesion` (`id_sesion`);

--
-- Indices de la tabla `ALUMNO`
--
ALTER TABLE `ALUMNO`
  ADD PRIMARY KEY (`id_alumno`),
  ADD UNIQUE KEY `uq_alumno_email_centro` (`alumno_email_corporativo`,`id_centro`),
  ADD KEY `fk_alumno_centro` (`id_centro`);

--
-- Indices de la tabla `ALUMNO_MODULO`
--
ALTER TABLE `ALUMNO_MODULO`
  ADD PRIMARY KEY (`id_alumno_modulo`),
  ADD UNIQUE KEY `uq_alumno_modulo_curso` (`id_alumno`,`id_modulo`,`id_curso`),
  ADD KEY `fk_am_modulo` (`id_modulo`),
  ADD KEY `fk_am_curso` (`id_curso`);

--
-- Indices de la tabla `BLOQUE_CONTENIDOS`
--
ALTER TABLE `BLOQUE_CONTENIDOS`
  ADD PRIMARY KEY (`id_bloque`),
  ADD KEY `fk_bloque_modulo` (`id_modulo`);

--
-- Indices de la tabla `CATEGORIA_SOFTSKILLS`
--
ALTER TABLE `CATEGORIA_SOFTSKILLS`
  ADD PRIMARY KEY (`id_categoria`),
  ADD UNIQUE KEY `sk_cat_nombre` (`sk_cat_nombre`);

--
-- Indices de la tabla `CENTRO_EDUCATIVO`
--
ALTER TABLE `CENTRO_EDUCATIVO`
  ADD PRIMARY KEY (`id_centro`),
  ADD UNIQUE KEY `ce_codigo_centro` (`ce_codigo_centro`);

--
-- Indices de la tabla `CICLO_FORMATIVO`
--
ALTER TABLE `CICLO_FORMATIVO`
  ADD PRIMARY KEY (`id_ciclo`),
  ADD UNIQUE KEY `cf_codigo_ciclo` (`cf_codigo_ciclo`),
  ADD KEY `fk_ciclo_familia` (`cf_id_familia`),
  ADD KEY `fk_ciclo_rama` (`cf_id_rama`);

--
-- Indices de la tabla `CLASE_HORARIO`
--
ALTER TABLE `CLASE_HORARIO`
  ADD PRIMARY KEY (`id_clase_horario`),
  ADD KEY `fk_horario_docente` (`id_docente`),
  ADD KEY `fk_horario_grupo` (`id_grupo`),
  ADD KEY `fk_horario_centro` (`id_centro`);

--
-- Indices de la tabla `COMPETENCIA_CPPS`
--
ALTER TABLE `COMPETENCIA_CPPS`
  ADD PRIMARY KEY (`id_competencia`),
  ADD KEY `fk_ccps_ciclo` (`id_ciclo`);

--
-- Indices de la tabla `CONFIGURACION_USUARIO`
--
ALTER TABLE `CONFIGURACION_USUARIO`
  ADD PRIMARY KEY (`id_configuracion`),
  ADD UNIQUE KEY `id_docente` (`id_docente`);

--
-- Indices de la tabla `CRITERIO_EVALUACION`
--
ALTER TABLE `CRITERIO_EVALUACION`
  ADD PRIMARY KEY (`id_ce`),
  ADD KEY `fk_ce_ra` (`id_ra`);

--
-- Indices de la tabla `CUALIFICACION`
--
ALTER TABLE `CUALIFICACION`
  ADD PRIMARY KEY (`id_cualificacion`),
  ADD KEY `fk_cualificacion_ciclo` (`id_ciclo`);

--
-- Indices de la tabla `CURSO_ACADEMICO`
--
ALTER TABLE `CURSO_ACADEMICO`
  ADD PRIMARY KEY (`id_curso`),
  ADD UNIQUE KEY `ca_codigo` (`ca_codigo`),
  ADD UNIQUE KEY `uq_curso_anios` (`ca_anio_inicio`,`ca_anio_fin`);

--
-- Indices de la tabla `DIARIO_CLASE`
--
ALTER TABLE `DIARIO_CLASE`
  ADD PRIMARY KEY (`id_diario`),
  ADD KEY `fk_diario_horario` (`id_clase_horario`),
  ADD KEY `fk_diario_sesion` (`id_sesion`);

--
-- Indices de la tabla `DOCENTE`
--
ALTER TABLE `DOCENTE`
  ADD PRIMARY KEY (`id_docente`),
  ADD UNIQUE KEY `docente_email` (`docente_email`),
  ADD KEY `fk_docente_centro` (`id_centro`);

--
-- Indices de la tabla `ELEMENTO_BLOQUE`
--
ALTER TABLE `ELEMENTO_BLOQUE`
  ADD PRIMARY KEY (`id_elemento`),
  ADD KEY `fk_elemento_bloque` (`id_bloque`);

--
-- Indices de la tabla `EVALUACION`
--
ALTER TABLE `EVALUACION`
  ADD PRIMARY KEY (`id_evaluacion`),
  ADD KEY `fk_evaluacion_actividad` (`id_actividad`);

--
-- Indices de la tabla `EVALUACION_CE`
--
ALTER TABLE `EVALUACION_CE`
  ADD PRIMARY KEY (`id_evaluacion_ce`),
  ADD UNIQUE KEY `uq_evaluacion_ce` (`id_evaluacion`,`id_ce`),
  ADD KEY `fk_evalce_ce` (`id_ce`);

--
-- Indices de la tabla `EVALUACION_SOFTSKILLS`
--
ALTER TABLE `EVALUACION_SOFTSKILLS`
  ADD PRIMARY KEY (`id_evaluacion_softskills`),
  ADD UNIQUE KEY `uq_evaluacion_skill` (`id_evaluacion`,`id_softskills_items`),
  ADD KEY `fk_evalskill_item` (`id_softskills_items`);

--
-- Indices de la tabla `FAMILIA_PROFESIONAL`
--
ALTER TABLE `FAMILIA_PROFESIONAL`
  ADD PRIMARY KEY (`id_familia`),
  ADD UNIQUE KEY `fp_nombre` (`fp_nombre`);

--
-- Indices de la tabla `GRUPO`
--
ALTER TABLE `GRUPO`
  ADD PRIMARY KEY (`id_grupo`),
  ADD KEY `fk_grupo_curso` (`id_curso`),
  ADD KEY `fk_grupo_moddoc` (`id_modulo_docente`);

--
-- Indices de la tabla `GRUPO_ALUMNO`
--
ALTER TABLE `GRUPO_ALUMNO`
  ADD PRIMARY KEY (`id_grupo_alumno`),
  ADD UNIQUE KEY `uq_grupo_alumno` (`id_grupo`,`id_alumno`),
  ADD KEY `fk_ga_alumno` (`id_alumno`);

--
-- Indices de la tabla `METODOLOGIA`
--
ALTER TABLE `METODOLOGIA`
  ADD PRIMARY KEY (`id_metodologia`);

--
-- Indices de la tabla `MODULO`
--
ALTER TABLE `MODULO`
  ADD PRIMARY KEY (`id_modulo`);

--
-- Indices de la tabla `MODULO_CICLO`
--
ALTER TABLE `MODULO_CICLO`
  ADD PRIMARY KEY (`id_modulo_ciclo`),
  ADD UNIQUE KEY `uq_modulo_ciclo` (`id_modulo`,`id_ciclo`),
  ADD KEY `fk_mc_ciclo` (`id_ciclo`);

--
-- Indices de la tabla `MODULO_DOCENTE`
--
ALTER TABLE `MODULO_DOCENTE`
  ADD PRIMARY KEY (`id_modulo_docente`),
  ADD UNIQUE KEY `uq_docente_modulo_curso` (`id_docente`,`id_modulo`,`id_curso`),
  ADD KEY `fk_md_modulo` (`id_modulo`),
  ADD KEY `fk_md_curso` (`id_curso`);

--
-- Indices de la tabla `OBJETIVO_GENERAL`
--
ALTER TABLE `OBJETIVO_GENERAL`
  ADD PRIMARY KEY (`id_objetivo_general`),
  ADD KEY `fk_objetivo_ciclo` (`id_ciclo`);

--
-- Indices de la tabla `ODS`
--
ALTER TABLE `ODS`
  ADD PRIMARY KEY (`id_ods`),
  ADD UNIQUE KEY `uq_ods_codigo` (`ods_codigo`);

--
-- Indices de la tabla `ODS_META`
--
ALTER TABLE `ODS_META`
  ADD PRIMARY KEY (`id_meta`),
  ADD UNIQUE KEY `uq_meta_cod_ods` (`id_ods`,`meta_codigo`),
  ADD KEY `fk_meta_ods` (`id_ods`);

--
-- Indices de la tabla `PROSPECTIVA`
--
ALTER TABLE `PROSPECTIVA`
  ADD PRIMARY KEY (`id_prospectiva`),
  ADD KEY `fk_prospectiva_ciclo` (`id_ciclo`);

--
-- Indices de la tabla `RAMA_CONOCIMIENTO`
--
ALTER TABLE `RAMA_CONOCIMIENTO`
  ADD PRIMARY KEY (`id_rama`),
  ADD UNIQUE KEY `rc_nombre` (`rc_nombre`);

--
-- Indices de la tabla `RESULTADO_APRENDIZAJE`
--
ALTER TABLE `RESULTADO_APRENDIZAJE`
  ADD PRIMARY KEY (`id_ra`),
  ADD KEY `fk_ra_modulo` (`id_modulo`);

--
-- Indices de la tabla `RETO_XXI`
--
ALTER TABLE `RETO_XXI`
  ADD PRIMARY KEY (`id_reto`),
  ADD UNIQUE KEY `uq_reto_slug` (`reto_slug`);

--
-- Indices de la tabla `SESION`
--
ALTER TABLE `SESION`
  ADD PRIMARY KEY (`id_sesion`),
  ADD KEY `fk_sesion_sda` (`id_sda`);

--
-- Indices de la tabla `SESION_CE`
--
ALTER TABLE `SESION_CE`
  ADD PRIMARY KEY (`id_sesion_ce`),
  ADD UNIQUE KEY `uq_sesion_ce` (`id_sesion`,`id_ce`),
  ADD KEY `idx_sesion_ce_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_ce_ce` (`id_ce`);

--
-- Indices de la tabla `SESION_COMPETENCIA`
--
ALTER TABLE `SESION_COMPETENCIA`
  ADD PRIMARY KEY (`id_sesion_competencia`),
  ADD UNIQUE KEY `uq_sesion_competencia` (`id_sesion`,`id_competencia`),
  ADD KEY `idx_sesion_comp_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_comp_comp` (`id_competencia`);

--
-- Indices de la tabla `SESION_CONTENIDO`
--
ALTER TABLE `SESION_CONTENIDO`
  ADD PRIMARY KEY (`id_sesion_contenido`),
  ADD UNIQUE KEY `uq_sesion_contenido` (`id_sesion`,`id_elemento`),
  ADD KEY `idx_sesion_cont_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_cont_elemento` (`id_elemento`);

--
-- Indices de la tabla `SESION_METODOLOGIA`
--
ALTER TABLE `SESION_METODOLOGIA`
  ADD PRIMARY KEY (`id_sesion_metodologia`),
  ADD UNIQUE KEY `uq_sesion_metodologia` (`id_sesion`,`id_metodologia`),
  ADD KEY `idx_sesion_met_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_met_metodologia` (`id_metodologia`);

--
-- Indices de la tabla `SESION_OBJETIVO`
--
ALTER TABLE `SESION_OBJETIVO`
  ADD PRIMARY KEY (`id_sesion_objetivo`),
  ADD UNIQUE KEY `uq_sesion_objetivo` (`id_sesion`,`id_objetivo_general`),
  ADD KEY `idx_sesion_obj_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_obj_objetivo` (`id_objetivo_general`);

--
-- Indices de la tabla `SESION_ODS_META`
--
ALTER TABLE `SESION_ODS_META`
  ADD PRIMARY KEY (`id_sesion_ods_meta`),
  ADD UNIQUE KEY `uq_sesion_ods_meta` (`id_sesion`,`id_meta`),
  ADD KEY `idx_sesion_ods_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_ods_meta` (`id_meta`);

--
-- Indices de la tabla `SESION_RETO`
--
ALTER TABLE `SESION_RETO`
  ADD PRIMARY KEY (`id_sesion_reto`),
  ADD UNIQUE KEY `uq_sesion_reto` (`id_sesion`,`id_reto`),
  ADD KEY `idx_sesion_reto_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_reto_reto` (`id_reto`);

--
-- Indices de la tabla `SESION_SOFTSKILLS`
--
ALTER TABLE `SESION_SOFTSKILLS`
  ADD PRIMARY KEY (`id_sesion_softskills`),
  ADD UNIQUE KEY `uq_sesion_softskills` (`id_sesion`,`id_softskills_items`),
  ADD KEY `idx_sesion_soft_sesion` (`id_sesion`),
  ADD KEY `idx_sesion_soft_item` (`id_softskills_items`);

--
-- Indices de la tabla `SITUACION_APRENDIZAJE`
--
ALTER TABLE `SITUACION_APRENDIZAJE`
  ADD PRIMARY KEY (`id_sda`),
  ADD KEY `fk_sda_docente` (`id_docente`),
  ADD KEY `idx_modulo_numero` (`id_modulo`,`sda_numero`);

--
-- Indices de la tabla `SOFTSKILLS_ITEMS`
--
ALTER TABLE `SOFTSKILLS_ITEMS`
  ADD PRIMARY KEY (`id_softskills_items`),
  ADD KEY `fk_sk_item_cat` (`id_categoria`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `ACTIVIDAD`
--
ALTER TABLE `ACTIVIDAD`
  MODIFY `id_actividad` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=149;

--
-- AUTO_INCREMENT de la tabla `ALUMNO`
--
ALTER TABLE `ALUMNO`
  MODIFY `id_alumno` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `ALUMNO_MODULO`
--
ALTER TABLE `ALUMNO_MODULO`
  MODIFY `id_alumno_modulo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT de la tabla `BLOQUE_CONTENIDOS`
--
ALTER TABLE `BLOQUE_CONTENIDOS`
  MODIFY `id_bloque` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT de la tabla `CATEGORIA_SOFTSKILLS`
--
ALTER TABLE `CATEGORIA_SOFTSKILLS`
  MODIFY `id_categoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `CENTRO_EDUCATIVO`
--
ALTER TABLE `CENTRO_EDUCATIVO`
  MODIFY `id_centro` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `CICLO_FORMATIVO`
--
ALTER TABLE `CICLO_FORMATIVO`
  MODIFY `id_ciclo` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `CLASE_HORARIO`
--
ALTER TABLE `CLASE_HORARIO`
  MODIFY `id_clase_horario` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `COMPETENCIA_CPPS`
--
ALTER TABLE `COMPETENCIA_CPPS`
  MODIFY `id_competencia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT de la tabla `CONFIGURACION_USUARIO`
--
ALTER TABLE `CONFIGURACION_USUARIO`
  MODIFY `id_configuracion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `CRITERIO_EVALUACION`
--
ALTER TABLE `CRITERIO_EVALUACION`
  MODIFY `id_ce` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=150;

--
-- AUTO_INCREMENT de la tabla `CUALIFICACION`
--
ALTER TABLE `CUALIFICACION`
  MODIFY `id_cualificacion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `CURSO_ACADEMICO`
--
ALTER TABLE `CURSO_ACADEMICO`
  MODIFY `id_curso` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `DIARIO_CLASE`
--
ALTER TABLE `DIARIO_CLASE`
  MODIFY `id_diario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `DOCENTE`
--
ALTER TABLE `DOCENTE`
  MODIFY `id_docente` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ELEMENTO_BLOQUE`
--
ALTER TABLE `ELEMENTO_BLOQUE`
  MODIFY `id_elemento` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=448;

--
-- AUTO_INCREMENT de la tabla `EVALUACION`
--
ALTER TABLE `EVALUACION`
  MODIFY `id_evaluacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=251;

--
-- AUTO_INCREMENT de la tabla `EVALUACION_CE`
--
ALTER TABLE `EVALUACION_CE`
  MODIFY `id_evaluacion_ce` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=328;

--
-- AUTO_INCREMENT de la tabla `EVALUACION_SOFTSKILLS`
--
ALTER TABLE `EVALUACION_SOFTSKILLS`
  MODIFY `id_evaluacion_softskills` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=123;

--
-- AUTO_INCREMENT de la tabla `FAMILIA_PROFESIONAL`
--
ALTER TABLE `FAMILIA_PROFESIONAL`
  MODIFY `id_familia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `GRUPO`
--
ALTER TABLE `GRUPO`
  MODIFY `id_grupo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `GRUPO_ALUMNO`
--
ALTER TABLE `GRUPO_ALUMNO`
  MODIFY `id_grupo_alumno` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT de la tabla `METODOLOGIA`
--
ALTER TABLE `METODOLOGIA`
  MODIFY `id_metodologia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT de la tabla `MODULO`
--
ALTER TABLE `MODULO`
  MODIFY `id_modulo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT de la tabla `MODULO_CICLO`
--
ALTER TABLE `MODULO_CICLO`
  MODIFY `id_modulo_ciclo` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `MODULO_DOCENTE`
--
ALTER TABLE `MODULO_DOCENTE`
  MODIFY `id_modulo_docente` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `OBJETIVO_GENERAL`
--
ALTER TABLE `OBJETIVO_GENERAL`
  MODIFY `id_objetivo_general` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=49;

--
-- AUTO_INCREMENT de la tabla `ODS`
--
ALTER TABLE `ODS`
  MODIFY `id_ods` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT de la tabla `ODS_META`
--
ALTER TABLE `ODS_META`
  MODIFY `id_meta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=170;

--
-- AUTO_INCREMENT de la tabla `PROSPECTIVA`
--
ALTER TABLE `PROSPECTIVA`
  MODIFY `id_prospectiva` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `RAMA_CONOCIMIENTO`
--
ALTER TABLE `RAMA_CONOCIMIENTO`
  MODIFY `id_rama` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `RESULTADO_APRENDIZAJE`
--
ALTER TABLE `RESULTADO_APRENDIZAJE`
  MODIFY `id_ra` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=47;

--
-- AUTO_INCREMENT de la tabla `RETO_XXI`
--
ALTER TABLE `RETO_XXI`
  MODIFY `id_reto` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT de la tabla `SESION`
--
ALTER TABLE `SESION`
  MODIFY `id_sesion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=164;

--
-- AUTO_INCREMENT de la tabla `SESION_CE`
--
ALTER TABLE `SESION_CE`
  MODIFY `id_sesion_ce` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=352;

--
-- AUTO_INCREMENT de la tabla `SESION_COMPETENCIA`
--
ALTER TABLE `SESION_COMPETENCIA`
  MODIFY `id_sesion_competencia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=51;

--
-- AUTO_INCREMENT de la tabla `SESION_CONTENIDO`
--
ALTER TABLE `SESION_CONTENIDO`
  MODIFY `id_sesion_contenido` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=259;

--
-- AUTO_INCREMENT de la tabla `SESION_METODOLOGIA`
--
ALTER TABLE `SESION_METODOLOGIA`
  MODIFY `id_sesion_metodologia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT de la tabla `SESION_OBJETIVO`
--
ALTER TABLE `SESION_OBJETIVO`
  MODIFY `id_sesion_objetivo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=49;

--
-- AUTO_INCREMENT de la tabla `SESION_ODS_META`
--
ALTER TABLE `SESION_ODS_META`
  MODIFY `id_sesion_ods_meta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=265;

--
-- AUTO_INCREMENT de la tabla `SESION_RETO`
--
ALTER TABLE `SESION_RETO`
  MODIFY `id_sesion_reto` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT de la tabla `SESION_SOFTSKILLS`
--
ALTER TABLE `SESION_SOFTSKILLS`
  MODIFY `id_sesion_softskills` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=89;

--
-- AUTO_INCREMENT de la tabla `SITUACION_APRENDIZAJE`
--
ALTER TABLE `SITUACION_APRENDIZAJE`
  MODIFY `id_sda` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SOFTSKILLS_ITEMS`
--
ALTER TABLE `SOFTSKILLS_ITEMS`
  MODIFY `id_softskills_items` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `ACTIVIDAD`
--
ALTER TABLE `ACTIVIDAD`
  ADD CONSTRAINT `fk_actividad_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE;

--
-- Filtros para la tabla `ALUMNO`
--
ALTER TABLE `ALUMNO`
  ADD CONSTRAINT `fk_alumno_centro` FOREIGN KEY (`id_centro`) REFERENCES `CENTRO_EDUCATIVO` (`id_centro`);

--
-- Filtros para la tabla `ALUMNO_MODULO`
--
ALTER TABLE `ALUMNO_MODULO`
  ADD CONSTRAINT `fk_am_alumno` FOREIGN KEY (`id_alumno`) REFERENCES `ALUMNO` (`id_alumno`),
  ADD CONSTRAINT `fk_am_curso` FOREIGN KEY (`id_curso`) REFERENCES `CURSO_ACADEMICO` (`id_curso`),
  ADD CONSTRAINT `fk_am_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `MODULO` (`id_modulo`);

--
-- Filtros para la tabla `BLOQUE_CONTENIDOS`
--
ALTER TABLE `BLOQUE_CONTENIDOS`
  ADD CONSTRAINT `fk_bloque_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `MODULO` (`id_modulo`);

--
-- Filtros para la tabla `CICLO_FORMATIVO`
--
ALTER TABLE `CICLO_FORMATIVO`
  ADD CONSTRAINT `fk_ciclo_familia` FOREIGN KEY (`cf_id_familia`) REFERENCES `FAMILIA_PROFESIONAL` (`id_familia`),
  ADD CONSTRAINT `fk_ciclo_rama` FOREIGN KEY (`cf_id_rama`) REFERENCES `RAMA_CONOCIMIENTO` (`id_rama`);

--
-- Filtros para la tabla `CLASE_HORARIO`
--
ALTER TABLE `CLASE_HORARIO`
  ADD CONSTRAINT `fk_horario_centro` FOREIGN KEY (`id_centro`) REFERENCES `CENTRO_EDUCATIVO` (`id_centro`),
  ADD CONSTRAINT `fk_horario_docente` FOREIGN KEY (`id_docente`) REFERENCES `DOCENTE` (`id_docente`),
  ADD CONSTRAINT `fk_horario_grupo` FOREIGN KEY (`id_grupo`) REFERENCES `GRUPO` (`id_grupo`);

--
-- Filtros para la tabla `COMPETENCIA_CPPS`
--
ALTER TABLE `COMPETENCIA_CPPS`
  ADD CONSTRAINT `fk_ccps_ciclo` FOREIGN KEY (`id_ciclo`) REFERENCES `CICLO_FORMATIVO` (`id_ciclo`);

--
-- Filtros para la tabla `CONFIGURACION_USUARIO`
--
ALTER TABLE `CONFIGURACION_USUARIO`
  ADD CONSTRAINT `fk_conf_docente` FOREIGN KEY (`id_docente`) REFERENCES `DOCENTE` (`id_docente`);

--
-- Filtros para la tabla `CRITERIO_EVALUACION`
--
ALTER TABLE `CRITERIO_EVALUACION`
  ADD CONSTRAINT `fk_ce_ra` FOREIGN KEY (`id_ra`) REFERENCES `RESULTADO_APRENDIZAJE` (`id_ra`);

--
-- Filtros para la tabla `CUALIFICACION`
--
ALTER TABLE `CUALIFICACION`
  ADD CONSTRAINT `fk_cualificacion_ciclo` FOREIGN KEY (`id_ciclo`) REFERENCES `CICLO_FORMATIVO` (`id_ciclo`);

--
-- Filtros para la tabla `DIARIO_CLASE`
--
ALTER TABLE `DIARIO_CLASE`
  ADD CONSTRAINT `fk_diario_horario` FOREIGN KEY (`id_clase_horario`) REFERENCES `CLASE_HORARIO` (`id_clase_horario`),
  ADD CONSTRAINT `fk_diario_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `DOCENTE`
--
ALTER TABLE `DOCENTE`
  ADD CONSTRAINT `fk_docente_centro` FOREIGN KEY (`id_centro`) REFERENCES `CENTRO_EDUCATIVO` (`id_centro`);

--
-- Filtros para la tabla `ELEMENTO_BLOQUE`
--
ALTER TABLE `ELEMENTO_BLOQUE`
  ADD CONSTRAINT `fk_elemento_bloque` FOREIGN KEY (`id_bloque`) REFERENCES `BLOQUE_CONTENIDOS` (`id_bloque`);

--
-- Filtros para la tabla `EVALUACION`
--
ALTER TABLE `EVALUACION`
  ADD CONSTRAINT `fk_evaluacion_actividad` FOREIGN KEY (`id_actividad`) REFERENCES `ACTIVIDAD` (`id_actividad`) ON DELETE CASCADE;

--
-- Filtros para la tabla `EVALUACION_CE`
--
ALTER TABLE `EVALUACION_CE`
  ADD CONSTRAINT `fk_evalce_ce` FOREIGN KEY (`id_ce`) REFERENCES `CRITERIO_EVALUACION` (`id_ce`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_evalce_evaluacion` FOREIGN KEY (`id_evaluacion`) REFERENCES `EVALUACION` (`id_evaluacion`) ON DELETE CASCADE;

--
-- Filtros para la tabla `EVALUACION_SOFTSKILLS`
--
ALTER TABLE `EVALUACION_SOFTSKILLS`
  ADD CONSTRAINT `fk_evalskill_evaluacion` FOREIGN KEY (`id_evaluacion`) REFERENCES `EVALUACION` (`id_evaluacion`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_evalskill_item` FOREIGN KEY (`id_softskills_items`) REFERENCES `SOFTSKILLS_ITEMS` (`id_softskills_items`) ON DELETE CASCADE;

--
-- Filtros para la tabla `GRUPO`
--
ALTER TABLE `GRUPO`
  ADD CONSTRAINT `fk_grupo_curso` FOREIGN KEY (`id_curso`) REFERENCES `CURSO_ACADEMICO` (`id_curso`),
  ADD CONSTRAINT `fk_grupo_moddoc` FOREIGN KEY (`id_modulo_docente`) REFERENCES `MODULO_DOCENTE` (`id_modulo_docente`);

--
-- Filtros para la tabla `GRUPO_ALUMNO`
--
ALTER TABLE `GRUPO_ALUMNO`
  ADD CONSTRAINT `fk_ga_alumno` FOREIGN KEY (`id_alumno`) REFERENCES `ALUMNO` (`id_alumno`),
  ADD CONSTRAINT `fk_ga_grupo` FOREIGN KEY (`id_grupo`) REFERENCES `GRUPO` (`id_grupo`);

--
-- Filtros para la tabla `MODULO_CICLO`
--
ALTER TABLE `MODULO_CICLO`
  ADD CONSTRAINT `fk_mc_ciclo` FOREIGN KEY (`id_ciclo`) REFERENCES `CICLO_FORMATIVO` (`id_ciclo`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_mc_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `MODULO` (`id_modulo`) ON DELETE CASCADE;

--
-- Filtros para la tabla `MODULO_DOCENTE`
--
ALTER TABLE `MODULO_DOCENTE`
  ADD CONSTRAINT `fk_md_curso` FOREIGN KEY (`id_curso`) REFERENCES `CURSO_ACADEMICO` (`id_curso`),
  ADD CONSTRAINT `fk_md_docente` FOREIGN KEY (`id_docente`) REFERENCES `DOCENTE` (`id_docente`),
  ADD CONSTRAINT `fk_md_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `MODULO` (`id_modulo`);

--
-- Filtros para la tabla `OBJETIVO_GENERAL`
--
ALTER TABLE `OBJETIVO_GENERAL`
  ADD CONSTRAINT `fk_objetivo_ciclo` FOREIGN KEY (`id_ciclo`) REFERENCES `CICLO_FORMATIVO` (`id_ciclo`);

--
-- Filtros para la tabla `ODS_META`
--
ALTER TABLE `ODS_META`
  ADD CONSTRAINT `fk_meta_ods` FOREIGN KEY (`id_ods`) REFERENCES `ODS` (`id_ods`) ON DELETE CASCADE;

--
-- Filtros para la tabla `PROSPECTIVA`
--
ALTER TABLE `PROSPECTIVA`
  ADD CONSTRAINT `fk_prospectiva_ciclo` FOREIGN KEY (`id_ciclo`) REFERENCES `CICLO_FORMATIVO` (`id_ciclo`);

--
-- Filtros para la tabla `RESULTADO_APRENDIZAJE`
--
ALTER TABLE `RESULTADO_APRENDIZAJE`
  ADD CONSTRAINT `fk_ra_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `MODULO` (`id_modulo`);

--
-- Filtros para la tabla `SESION`
--
ALTER TABLE `SESION`
  ADD CONSTRAINT `fk_sesion_sda` FOREIGN KEY (`id_sda`) REFERENCES `SITUACION_APRENDIZAJE` (`id_sda`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_CE`
--
ALTER TABLE `SESION_CE`
  ADD CONSTRAINT `fk_sesion_ce_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_COMPETENCIA`
--
ALTER TABLE `SESION_COMPETENCIA`
  ADD CONSTRAINT `fk_sesion_comp_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_CONTENIDO`
--
ALTER TABLE `SESION_CONTENIDO`
  ADD CONSTRAINT `fk_sesion_cont_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_METODOLOGIA`
--
ALTER TABLE `SESION_METODOLOGIA`
  ADD CONSTRAINT `fk_sesion_met_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_OBJETIVO`
--
ALTER TABLE `SESION_OBJETIVO`
  ADD CONSTRAINT `fk_sesion_obj_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_ODS_META`
--
ALTER TABLE `SESION_ODS_META`
  ADD CONSTRAINT `fk_sesion_ods_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_RETO`
--
ALTER TABLE `SESION_RETO`
  ADD CONSTRAINT `fk_sesion_reto_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SESION_SOFTSKILLS`
--
ALTER TABLE `SESION_SOFTSKILLS`
  ADD CONSTRAINT `fk_sesion_soft_sesion` FOREIGN KEY (`id_sesion`) REFERENCES `SESION` (`id_sesion`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `SITUACION_APRENDIZAJE`
--
ALTER TABLE `SITUACION_APRENDIZAJE`
  ADD CONSTRAINT `fk_sda_docente` FOREIGN KEY (`id_docente`) REFERENCES `DOCENTE` (`id_docente`),
  ADD CONSTRAINT `fk_sda_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `MODULO` (`id_modulo`);

--
-- Filtros para la tabla `SOFTSKILLS_ITEMS`
--
ALTER TABLE `SOFTSKILLS_ITEMS`
  ADD CONSTRAINT `fk_sk_item_cat` FOREIGN KEY (`id_categoria`) REFERENCES `CATEGORIA_SOFTSKILLS` (`id_categoria`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
