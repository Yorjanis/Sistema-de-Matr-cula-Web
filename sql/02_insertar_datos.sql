-- =====================================================
-- SISTEMA DE MATRÍCULA WEB - INSERCIÓN DE DATOS DE PRUEBA
-- =====================================================
-- Este script inserta datos representativos para probar
-- el funcionamiento del sistema de matrícula.
-- =====================================================

USE sistema_matricula_web;

-- =====================================================
-- INSERTAR ESTUDIANTES
-- =====================================================
INSERT INTO estudiante (cedula, nombre, apellido, fecha_nacimiento, email, telefono, direccion, estado) VALUES
('1234567890', 'María', 'González', '2000-05-15', 'maria.gonzalez@email.com', '3001234567', 'Calle 123 #45-67, Bogotá', TRUE),
('2345678901', 'Juan', 'Rodríguez', '1999-08-22', 'juan.rodriguez@email.com', '3002345678', 'Carrera 78 #90-12, Medellín', TRUE),
('3456789012', 'Ana', 'López', '2001-03-10', 'ana.lopez@email.com', '3003456789', 'Avenida 56 #78-90, Cali', TRUE),
('4567890123', 'Carlos', 'Martínez', '1998-12-05', 'carlos.martinez@email.com', '3004567890', 'Calle 34 #56-78, Barranquilla', TRUE),
('5678901234', 'Laura', 'Hernández', '2002-07-18', 'laura.hernandez@email.com', '3005678901', 'Carrera 12 #34-56, Bucaramanga', TRUE),
('6789012345', 'Diego', 'Pérez', '1997-11-30', 'diego.perez@email.com', '3006789012', 'Avenida 90 #12-34, Cartagena', TRUE),
('7890123456', 'Sofía', 'García', '2003-01-25', 'sofia.garcia@email.com', '3007890123', 'Calle 67 #89-01, Pereira', TRUE),
('8901234567', 'Andrés', 'Torres', '1996-09-14', 'andres.torres@email.com', '3008901234', 'Carrera 45 #67-89, Manizales', TRUE),
('9012345678', 'Valentina', 'Ramírez', '2004-04-08', 'valentina.ramirez@email.com', '3009012345', 'Avenida 23 #45-67, Ibagué', TRUE),
('0123456789', 'Felipe', 'Jiménez', '1995-06-20', 'felipe.jimenez@email.com', '3000123456', 'Calle 89 #01-23, Neiva', TRUE);

-- =====================================================
-- INSERTAR PROFESORES
-- =====================================================
INSERT INTO profesor (cedula, nombre, apellido, especialidad, email, telefono, estado) VALUES
('9876543210', 'Dr. Roberto', 'Silva', 'Matemáticas', 'roberto.silva@universidad.edu.co', '3101234567', TRUE),
('8765432109', 'Dra. Carmen', 'Vargas', 'Física', 'carmen.vargas@universidad.edu.co', '3102345678', TRUE),
('7654321098', 'Dr. Alberto', 'Mendoza', 'Química', 'alberto.mendoza@universidad.edu.co', '3103456789', TRUE),
('6543210987', 'Dra. Patricia', 'Rojas', 'Biología', 'patricia.rojas@universidad.edu.co', '3104567890', TRUE),
('5432109876', 'Dr. Fernando', 'Castro', 'Historia', 'fernando.castro@universidad.edu.co', '3105678901', TRUE),
('4321098765', 'Dra. Isabel', 'Morales', 'Literatura', 'isabel.morales@universidad.edu.co', '3106789012', TRUE),
('3210987654', 'Dr. Ricardo', 'Ortiz', 'Economía', 'ricardo.ortiz@universidad.edu.co', '3107890123', TRUE),
('2109876543', 'Dra. Elena', 'Flores', 'Psicología', 'elena.flores@universidad.edu.co', '3108901234', TRUE),
('1098765432', 'Dr. Manuel', 'Reyes', 'Ingeniería', 'manuel.reyes@universidad.edu.co', '3109012345', TRUE),
('0987654321', 'Dra. Lucía', 'Moreno', 'Medicina', 'lucia.moreno@universidad.edu.co', '3100123456', TRUE);

-- =====================================================
-- INSERTAR CURSOS
-- =====================================================
INSERT INTO curso (codigo, nombre, descripcion, creditos, duracion_horas, estado) VALUES
('MAT101', 'Cálculo Diferencial', 'Fundamentos del cálculo diferencial y sus aplicaciones', 4, 64, TRUE),
('MAT102', 'Cálculo Integral', 'Cálculo integral y sus aplicaciones en problemas reales', 4, 64, TRUE),
('FIS101', 'Física Mecánica', 'Principios fundamentales de la mecánica clásica', 3, 48, TRUE),
('FIS102', 'Física Eléctrica', 'Conceptos básicos de electricidad y magnetismo', 3, 48, TRUE),
('QUI101', 'Química General', 'Principios fundamentales de la química', 3, 48, TRUE),
('BIO101', 'Biología Celular', 'Estructura y función de las células', 3, 48, TRUE),
('HIS101', 'Historia Universal', 'Desarrollo histórico de las civilizaciones', 2, 32, TRUE),
('LIT101', 'Literatura Universal', 'Análisis de obras literarias clásicas', 2, 32, TRUE),
('ECO101', 'Microeconomía', 'Principios básicos de la economía', 3, 48, TRUE),
('PSI101', 'Psicología General', 'Fundamentos de la psicología humana', 3, 48, TRUE),
('ING101', 'Programación Básica', 'Introducción a la programación de computadoras', 3, 48, TRUE),
('MED101', 'Anatomía Humana', 'Estructura del cuerpo humano', 4, 64, TRUE);

-- =====================================================
-- INSERTAR GRUPOS
-- =====================================================
INSERT INTO grupo (id_curso, id_profesor, codigo_grupo, cupo_maximo, cupo_actual, horario, aula, periodo, estado) VALUES
(1, 1, 'MAT101-001', 25, 0, 'Lunes y Miércoles 8:00-10:00', 'Aula 101', '2025-1', TRUE),
(1, 1, 'MAT101-002', 25, 0, 'Martes y Jueves 14:00-16:00', 'Aula 102', '2025-1', TRUE),
(2, 1, 'MAT102-001', 25, 0, 'Lunes y Miércoles 10:00-12:00', 'Aula 103', '2025-1', TRUE),
(3, 2, 'FIS101-001', 30, 0, 'Martes y Jueves 8:00-10:00', 'Laboratorio Física 1', '2025-1', TRUE),
(3, 2, 'FIS101-002', 30, 0, 'Lunes y Miércoles 14:00-16:00', 'Laboratorio Física 2', '2025-1', TRUE),
(4, 2, 'FIS102-001', 30, 0, 'Martes y Jueves 10:00-12:00', 'Laboratorio Física 1', '2025-1', TRUE),
(5, 3, 'QUI101-001', 25, 0, 'Lunes y Miércoles 14:00-16:00', 'Laboratorio Química 1', '2025-1', TRUE),
(6, 4, 'BIO101-001', 25, 0, 'Martes y Jueves 14:00-16:00', 'Laboratorio Biología 1', '2025-1', TRUE),
(7, 5, 'HIS101-001', 35, 0, 'Viernes 8:00-12:00', 'Aula 201', '2025-1', TRUE),
(8, 6, 'LIT101-001', 35, 0, 'Viernes 14:00-18:00', 'Aula 202', '2025-1', TRUE),
(9, 7, 'ECO101-001', 30, 0, 'Lunes y Miércoles 16:00-18:00', 'Aula 203', '2025-1', TRUE),
(10, 8, 'PSI101-001', 30, 0, 'Martes y Jueves 16:00-18:00', 'Aula 204', '2025-1', TRUE),
(11, 9, 'ING101-001', 25, 0, 'Lunes y Miércoles 18:00-20:00', 'Laboratorio Computación 1', '2025-1', TRUE),
(12, 10, 'MED101-001', 20, 0, 'Martes y Jueves 18:00-20:00', 'Laboratorio Anatomía 1', '2025-1', TRUE);

-- =====================================================
-- INSERTAR MATRÍCULAS
-- =====================================================
INSERT INTO matricula (id_estudiante, id_grupo, fecha_matricula, estado, nota_final) VALUES
(1, 1, '2025-01-15', 'activa', NULL),
(1, 4, '2025-01-15', 'activa', NULL),
(2, 1, '2025-01-16', 'activa', NULL),
(2, 7, '2025-01-16', 'activa', NULL),
(3, 2, '2025-01-17', 'activa', NULL),
(3, 5, '2025-01-17', 'activa', NULL),
(4, 2, '2025-01-18', 'activa', NULL),
(4, 8, '2025-01-18', 'activa', NULL),
(5, 3, '2025-01-19', 'activa', NULL),
(5, 9, '2025-01-19', 'activa', NULL),
(6, 3, '2025-01-20', 'activa', NULL),
(6, 10, '2025-01-20', 'activa', NULL),
(7, 4, '2025-01-21', 'activa', NULL),
(7, 11, '2025-01-21', 'activa', NULL),
(8, 5, '2025-01-22', 'activa', NULL),
(8, 12, '2025-01-22', 'activa', NULL),
(9, 6, '2025-01-23', 'activa', NULL),
(9, 13, '2025-01-23', 'activa', NULL),
(10, 6, '2025-01-24', 'activa', NULL),
(10, 14, '2025-01-24', 'activa', NULL);

-- =====================================================
-- ACTUALIZAR CUPOS ACTUALES (los triggers ya lo hicieron automáticamente)
-- =====================================================

-- =====================================================
-- VERIFICAR DATOS INSERTADOS
-- =====================================================
SELECT 'VERIFICACIÓN DE DATOS INSERTADOS' AS titulo;

SELECT 'ESTUDIANTES' AS tabla, COUNT(*) AS total FROM estudiante;
SELECT 'PROFESORES' AS tabla, COUNT(*) AS total FROM profesor;
SELECT 'CURSOS' AS tabla, COUNT(*) AS total FROM curso;
SELECT 'GRUPOS' AS tabla, COUNT(*) AS total FROM grupo;
SELECT 'MATRÍCULAS' AS tabla, COUNT(*) AS total FROM matricula;

-- Mostrar algunos ejemplos de datos
SELECT 'EJEMPLO DE ESTUDIANTES:' AS titulo;
SELECT cedula, CONCAT(nombre, ' ', apellido) AS nombre_completo, email FROM estudiante LIMIT 5;

SELECT 'EJEMPLO DE PROFESORES:' AS titulo;
SELECT cedula, CONCAT(nombre, ' ', apellido) AS nombre_completo, especialidad FROM profesor LIMIT 5;

SELECT 'EJEMPLO DE CURSOS:' AS titulo;
SELECT codigo, nombre, creditos, duracion_horas FROM curso LIMIT 5;

SELECT 'EJEMPLO DE GRUPOS:' AS titulo;
SELECT g.codigo_grupo, c.nombre AS curso, CONCAT(p.nombre, ' ', p.apellido) AS profesor, g.horario, g.aula 
FROM grupo g 
JOIN curso c ON g.id_curso = c.id_curso 
JOIN profesor p ON g.id_profesor = p.id_profesor 
LIMIT 5;

SELECT 'EJEMPLO DE MATRÍCULAS:' AS titulo;
SELECT m.id_matricula, CONCAT(e.nombre, ' ', e.apellido) AS estudiante, g.codigo_grupo, m.fecha_matricula, m.estado
FROM matricula m
JOIN estudiante e ON m.id_estudiante = e.id_estudiante
JOIN grupo g ON m.id_grupo = g.id_grupo
LIMIT 5;

-- Verificar cupos actualizados
SELECT 'VERIFICACIÓN DE CUPOS:' AS titulo;
SELECT g.codigo_grupo, c.nombre AS curso, g.cupo_maximo, g.cupo_actual, (g.cupo_maximo - g.cupo_actual) AS cupo_disponible
FROM grupo g
JOIN curso c ON g.id_curso = c.id_curso
WHERE g.cupo_actual > 0;

SELECT 'DATOS INSERTADOS EXITOSAMENTE' AS mensaje;
