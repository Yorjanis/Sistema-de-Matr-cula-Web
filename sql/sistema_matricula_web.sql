-- =====================================================
-- SISTEMA DE MATRÍCULA WEB - CREACIÓN DE TABLAS
-- =====================================================
-- Este script crea todas las tablas necesarias para el sistema
-- de matrícula de estudiantes en una institución educativa.
-- =====================================================

-- Crear la base de datos si no existe
CREATE DATABASE IF NOT EXISTS sistema_matricula_web;
USE sistema_matricula_web;

-- =====================================================
-- TABLA: ESTUDIANTE
-- =====================================================
CREATE TABLE estudiante (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefono VARCHAR(20) NULL,
    direccion TEXT NULL,
    estado BOOLEAN DEFAULT TRUE NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Índices para mejorar el rendimiento
    INDEX idx_estudiante_nombre (nombre),
    INDEX idx_estudiante_apellido (apellido),
    INDEX idx_estudiante_estado (estado)
);

-- =====================================================
-- TABLA: PROFESOR
-- =====================================================
CREATE TABLE profesor (
    id_profesor INT AUTO_INCREMENT PRIMARY KEY,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    especialidad VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefono VARCHAR(20) NULL,
    estado BOOLEAN DEFAULT TRUE NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Índices para mejorar el rendimiento
    INDEX idx_profesor_nombre (nombre),
    INDEX idx_profesor_apellido (apellido),
    INDEX idx_profesor_especialidad (especialidad),
    INDEX idx_profesor_estado (estado)
);

-- =====================================================
-- TABLA: CURSO
-- =====================================================
CREATE TABLE curso (
    id_curso INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT NULL,
    creditos INT NOT NULL,
    duracion_horas INT NOT NULL,
    estado BOOLEAN DEFAULT TRUE NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Restricciones de dominio
    CONSTRAINT chk_curso_creditos CHECK (creditos > 0),
    CONSTRAINT chk_curso_duracion CHECK (duracion_horas > 0),
    
    -- Índices para mejorar el rendimiento
    INDEX idx_curso_nombre (nombre),
    INDEX idx_curso_estado (estado)
);

-- =====================================================
-- TABLA: GRUPO
-- =====================================================
CREATE TABLE grupo (
    id_grupo INT AUTO_INCREMENT PRIMARY KEY,
    id_curso INT NOT NULL,
    id_profesor INT NOT NULL,
    codigo_grupo VARCHAR(20) NOT NULL UNIQUE,
    cupo_maximo INT NOT NULL,
    cupo_actual INT DEFAULT 0,
    horario VARCHAR(100) NOT NULL,
    aula VARCHAR(50) NOT NULL,
    periodo VARCHAR(20) NOT NULL,
    estado BOOLEAN DEFAULT TRUE NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Claves foráneas
    FOREIGN KEY (id_curso) REFERENCES curso(id_curso) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (id_profesor) REFERENCES profesor(id_profesor) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    -- Restricciones de dominio
    CONSTRAINT chk_grupo_cupo_maximo CHECK (cupo_maximo > 0),
    CONSTRAINT chk_grupo_cupo_actual CHECK (cupo_actual >= 0),
    CONSTRAINT chk_grupo_cupo_valido CHECK (cupo_actual <= cupo_maximo),
    
    -- Índices para mejorar el rendimiento
    INDEX idx_grupo_curso (id_curso),
    INDEX idx_grupo_profesor (id_profesor),
    INDEX idx_grupo_periodo (periodo),
    INDEX idx_grupo_estado (estado)
);

-- =====================================================
-- TABLA: MATRICULA
-- =====================================================
CREATE TABLE matricula (
    id_matricula INT AUTO_INCREMENT PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_grupo INT NOT NULL,
    fecha_matricula DATE NOT NULL,
    estado ENUM('activa', 'cancelada', 'finalizada') DEFAULT 'activa' NOT NULL,
    nota_final DECIMAL(4,2) NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Claves foráneas
    FOREIGN KEY (id_estudiante) REFERENCES estudiante(id_estudiante) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (id_grupo) REFERENCES grupo(id_grupo) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    -- Restricciones de negocio
    CONSTRAINT chk_matricula_nota CHECK (nota_final >= 0 AND nota_final <= 10),
    CONSTRAINT uk_estudiante_grupo UNIQUE (id_estudiante, id_grupo),
    
    -- Índices para mejorar el rendimiento
    INDEX idx_matricula_estudiante (id_estudiante),
    INDEX idx_matricula_grupo (id_grupo),
    INDEX idx_matricula_fecha (fecha_matricula),
    INDEX idx_matricula_estado (estado)
);

-- =====================================================
-- TRIGGERS PARA MANTENER INTEGRIDAD
-- =====================================================

-- Trigger para actualizar cupo_actual cuando se inserta una matrícula
DELIMITER //
CREATE TRIGGER tr_matricula_insert_cupo
AFTER INSERT ON matricula
FOR EACH ROW
BEGIN
    UPDATE grupo 
    SET cupo_actual = cupo_actual + 1 
    WHERE id_grupo = NEW.id_grupo;
END//

-- Trigger para actualizar cupo_actual cuando se elimina una matrícula
CREATE TRIGGER tr_matricula_delete_cupo
AFTER DELETE ON matricula
FOR EACH ROW
BEGIN
    UPDATE grupo 
    SET cupo_actual = cupo_actual - 1 
    WHERE id_grupo = OLD.id_grupo;
END//

-- Trigger para validar cupo antes de insertar matrícula
CREATE TRIGGER tr_matricula_validate_cupo
BEFORE INSERT ON matricula
FOR EACH ROW
BEGIN
    DECLARE cupo_disponible INT;
    
    SELECT (cupo_maximo - cupo_actual) INTO cupo_disponible
    FROM grupo 
    WHERE id_grupo = NEW.id_grupo;
    
    IF cupo_disponible <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No hay cupo disponible en este grupo';
    END IF;
END//

DELIMITER ;

-- =====================================================
-- VISTAS ÚTILES PARA CONSULTAS FRECUENTES
-- =====================================================

-- Vista para ver información completa de matrículas
CREATE VIEW v_matriculas_completas AS
SELECT 
    m.id_matricula,
    e.cedula AS cedula_estudiante,
    CONCAT(e.nombre, ' ', e.apellido) AS nombre_estudiante,
    c.codigo AS codigo_curso,
    c.nombre AS nombre_curso,
    g.codigo_grupo,
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    g.horario,
    g.aula,
    g.periodo,
    m.fecha_matricula,
    m.estado AS estado_matricula,
    m.nota_final
FROM matricula m
JOIN estudiante e ON m.id_estudiante = e.id_estudiante
JOIN grupo g ON m.id_grupo = g.id_grupo
JOIN curso c ON g.id_curso = c.id_curso
JOIN profesor p ON g.id_profesor = p.id_profesor;

-- Vista para ver grupos con información de cupo
CREATE VIEW v_grupos_cupo AS
SELECT 
    g.id_grupo,
    g.codigo_grupo,
    c.nombre AS nombre_curso,
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    g.cupo_maximo,
    g.cupo_actual,
    (g.cupo_maximo - g.cupo_actual) AS cupo_disponible,
    g.horario,
    g.aula,
    g.periodo,
    g.estado
FROM grupo g
JOIN curso c ON g.id_curso = c.id_curso
JOIN profesor p ON g.id_profesor = p.id_profesor;

-- =====================================================
-- MENSAJE DE CONFIRMACIÓN
-- =====================================================
SELECT 'TABLAS CREADAS EXITOSAMENTE' AS mensaje;
SELECT 'Base de datos: sistema_matricula_web' AS base_datos;
SELECT COUNT(*) AS total_tablas FROM information_schema.tables 
WHERE table_schema = 'sistema_matricula_web' AND table_type = 'BASE TABLE';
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
-- =====================================================
-- SISTEMA DE MATRÍCULA WEB - PROCEDIMIENTOS ALMACENADOS
-- =====================================================
-- Este script contiene procedimientos almacenados para realizar
-- las operaciones CRUD (Create, Read, Update, Delete) en las
-- principales entidades del sistema.
-- =====================================================

USE sistema_matricula_web;

-- =====================================================
-- PROCEDIMIENTOS PARA ESTUDIANTES
-- =====================================================

-- Procedimiento para insertar un nuevo estudiante
DELIMITER //
CREATE PROCEDURE sp_insertar_estudiante(
    IN p_cedula VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_apellido VARCHAR(100),
    IN p_fecha_nacimiento DATE,
    IN p_email VARCHAR(150),
    IN p_telefono VARCHAR(20),
    IN p_direccion TEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO estudiante (cedula, nombre, apellido, fecha_nacimiento, email, telefono, direccion)
    VALUES (p_cedula, p_nombre, p_apellido, p_fecha_nacimiento, p_email, p_telefono, p_direccion);
    
    SELECT 'Estudiante insertado exitosamente' AS mensaje, LAST_INSERT_ID() AS id_estudiante;
    
    COMMIT;
END//

-- Procedimiento para actualizar un estudiante
CREATE PROCEDURE sp_actualizar_estudiante(
    IN p_id_estudiante INT,
    IN p_cedula VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_apellido VARCHAR(100),
    IN p_fecha_nacimiento DATE,
    IN p_email VARCHAR(150),
    IN p_telefono VARCHAR(20),
    IN p_direccion TEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    UPDATE estudiante 
    SET cedula = p_cedula,
        nombre = p_nombre,
        apellido = p_apellido,
        fecha_nacimiento = p_fecha_nacimiento,
        email = p_email,
        telefono = p_telefono,
        direccion = p_direccion
    WHERE id_estudiante = p_id_estudiante;
    
    IF ROW_COUNT() > 0 THEN
        SELECT 'Estudiante actualizado exitosamente' AS mensaje;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se encontró el estudiante especificado';
    END IF;
    
    COMMIT;
END//

-- Procedimiento para eliminar un estudiante (cambiar estado a inactivo)
CREATE PROCEDURE sp_eliminar_estudiante(IN p_id_estudiante INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    UPDATE estudiante SET estado = FALSE WHERE id_estudiante = p_id_estudiante;
    
    IF ROW_COUNT() > 0 THEN
        SELECT 'Estudiante eliminado exitosamente' AS mensaje;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se encontró el estudiante especificado';
    END IF;
    
    COMMIT;
END//

-- Procedimiento para consultar estudiantes
CREATE PROCEDURE sp_consultar_estudiantes(
    IN p_estado BOOLEAN DEFAULT NULL,
    IN p_busqueda VARCHAR(100) DEFAULT NULL
)
BEGIN
    SELECT 
        id_estudiante,
        cedula,
        nombre,
        apellido,
        fecha_nacimiento,
        email,
        telefono,
        direccion,
        estado,
        fecha_creacion
    FROM estudiante
    WHERE (p_estado IS NULL OR estado = p_estado)
    AND (p_busqueda IS NULL OR 
         nombre LIKE CONCAT('%', p_busqueda, '%') OR 
         apellido LIKE CONCAT('%', p_busqueda, '%') OR
         cedula LIKE CONCAT('%', p_busqueda, '%'))
    ORDER BY apellido, nombre;
END//

-- =====================================================
-- PROCEDIMIENTOS PARA PROFESORES
-- =====================================================

-- Procedimiento para insertar un nuevo profesor
CREATE PROCEDURE sp_insertar_profesor(
    IN p_cedula VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_apellido VARCHAR(100),
    IN p_especialidad VARCHAR(100),
    IN p_email VARCHAR(150),
    IN p_telefono VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO profesor (cedula, nombre, apellido, especialidad, email, telefono)
    VALUES (p_cedula, p_nombre, p_apellido, p_especialidad, p_email, p_telefono);
    
    SELECT 'Profesor insertado exitosamente' AS mensaje, LAST_INSERT_ID() AS id_profesor;
    
    COMMIT;
END//

-- Procedimiento para consultar profesores
CREATE PROCEDURE sp_consultar_profesores(
    IN p_estado BOOLEAN DEFAULT NULL,
    IN p_especialidad VARCHAR(100) DEFAULT NULL
)
BEGIN
    SELECT 
        id_profesor,
        cedula,
        nombre,
        apellido,
        especialidad,
        email,
        telefono,
        estado,
        fecha_creacion
    FROM profesor
    WHERE (p_estado IS NULL OR estado = p_estado)
    AND (p_especialidad IS NULL OR especialidad = p_especialidad)
    ORDER BY apellido, nombre;
END//

-- =====================================================
-- PROCEDIMIENTOS PARA CURSOS
-- =====================================================

-- Procedimiento para insertar un nuevo curso
CREATE PROCEDURE sp_insertar_curso(
    IN p_codigo VARCHAR(20),
    IN p_nombre VARCHAR(200),
    IN p_descripcion TEXT,
    IN p_creditos INT,
    IN p_duracion_horas INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO curso (codigo, nombre, descripcion, creditos, duracion_horas)
    VALUES (p_codigo, p_nombre, p_descripcion, p_creditos, p_duracion_horas);
    
    SELECT 'Curso insertado exitosamente' AS mensaje, LAST_INSERT_ID() AS id_curso;
    
    COMMIT;
END//

-- Procedimiento para consultar cursos
CREATE PROCEDURE sp_consultar_cursos(
    IN p_estado BOOLEAN DEFAULT NULL,
    IN p_creditos INT DEFAULT NULL
)
BEGIN
    SELECT 
        id_curso,
        codigo,
        nombre,
        descripcion,
        creditos,
        duracion_horas,
        estado,
        fecha_creacion
    FROM curso
    WHERE (p_estado IS NULL OR estado = p_estado)
    AND (p_creditos IS NULL OR creditos = p_creditos)
    ORDER BY nombre;
END//

-- =====================================================
-- PROCEDIMIENTOS PARA GRUPOS
-- =====================================================

-- Procedimiento para insertar un nuevo grupo
CREATE PROCEDURE sp_insertar_grupo(
    IN p_id_curso INT,
    IN p_id_profesor INT,
    IN p_codigo_grupo VARCHAR(20),
    IN p_cupo_maximo INT,
    IN p_horario VARCHAR(100),
    IN p_aula VARCHAR(50),
    IN p_periodo VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO grupo (id_curso, id_profesor, codigo_grupo, cupo_maximo, horario, aula, periodo)
    VALUES (p_id_curso, p_id_profesor, p_codigo_grupo, p_cupo_maximo, p_horario, p_aula, p_periodo);
    
    SELECT 'Grupo insertado exitosamente' AS mensaje, LAST_INSERT_ID() AS id_grupo;
    
    COMMIT;
END//

-- Procedimiento para consultar grupos con información completa
CREATE PROCEDURE sp_consultar_grupos(
    IN p_periodo VARCHAR(20) DEFAULT NULL,
    IN p_id_curso INT DEFAULT NULL,
    IN p_id_profesor INT DEFAULT NULL
)
BEGIN
    SELECT 
        g.id_grupo,
        g.codigo_grupo,
        c.nombre AS nombre_curso,
        c.codigo AS codigo_curso,
        CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
        g.cupo_maximo,
        g.cupo_actual,
        (g.cupo_maximo - g.cupo_actual) AS cupo_disponible,
        g.horario,
        g.aula,
        g.periodo,
        g.estado
    FROM grupo g
    JOIN curso c ON g.id_curso = c.id_curso
    JOIN profesor p ON g.id_profesor = p.id_profesor
    WHERE (p_periodo IS NULL OR g.periodo = p_periodo)
    AND (p_id_curso IS NULL OR g.id_curso = p_id_curso)
    AND (p_id_profesor IS NULL OR g.id_profesor = p_id_profesor)
    ORDER BY c.nombre, g.codigo_grupo;
END//

-- =====================================================
-- PROCEDIMIENTOS PARA MATRÍCULAS
-- =====================================================

-- Procedimiento para insertar una nueva matrícula
CREATE PROCEDURE sp_insertar_matricula(
    IN p_id_estudiante INT,
    IN p_id_grupo INT,
    IN p_fecha_matricula DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO matricula (id_estudiante, id_grupo, fecha_matricula)
    VALUES (p_id_estudiante, p_id_grupo, p_fecha_matricula);
    
    SELECT 'Matrícula realizada exitosamente' AS mensaje, LAST_INSERT_ID() AS id_matricula;
    
    COMMIT;
END//

-- Procedimiento para cancelar una matrícula
CREATE PROCEDURE sp_cancelar_matricula(IN p_id_matricula INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    UPDATE matricula SET estado = 'cancelada' WHERE id_matricula = p_id_matricula;
    
    IF ROW_COUNT() > 0 THEN
        SELECT 'Matrícula cancelada exitosamente' AS mensaje;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se encontró la matrícula especificada';
    END IF;
    
    COMMIT;
END//

-- Procedimiento para finalizar una matrícula con nota
CREATE PROCEDURE sp_finalizar_matricula(
    IN p_id_matricula INT,
    IN p_nota_final DECIMAL(4,2)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    UPDATE matricula 
    SET estado = 'finalizada', nota_final = p_nota_final 
    WHERE id_matricula = p_id_matricula;
    
    IF ROW_COUNT() > 0 THEN
        SELECT 'Matrícula finalizada exitosamente' AS mensaje;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se encontró la matrícula especificada';
    END IF;
    
    COMMIT;
END//

-- Procedimiento para consultar matrículas
CREATE PROCEDURE sp_consultar_matriculas(
    IN p_id_estudiante INT DEFAULT NULL,
    IN p_id_grupo INT DEFAULT NULL,
    IN p_estado VARCHAR(20) DEFAULT NULL
)
BEGIN
    SELECT 
        m.id_matricula,
        e.cedula AS cedula_estudiante,
        CONCAT(e.nombre, ' ', e.apellido) AS nombre_estudiante,
        c.nombre AS nombre_curso,
        g.codigo_grupo,
        CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
        m.fecha_matricula,
        m.estado,
        m.nota_final
    FROM matricula m
    JOIN estudiante e ON m.id_estudiante = e.id_estudiante
    JOIN grupo g ON m.id_grupo = g.id_grupo
    JOIN curso c ON g.id_curso = c.id_curso
    JOIN profesor p ON g.id_profesor = p.id_profesor
    WHERE (p_id_estudiante IS NULL OR m.id_estudiante = p_id_estudiante)
    AND (p_id_grupo IS NULL OR m.id_grupo = p_id_grupo)
    AND (p_estado IS NULL OR m.estado = p_estado)
    ORDER BY m.fecha_matricula DESC;
END//

-- =====================================================
-- PROCEDIMIENTOS DE REPORTES
-- =====================================================

-- Procedimiento para reporte de cupos por grupo
CREATE PROCEDURE sp_reporte_cupos_grupos(IN p_periodo VARCHAR(20))
BEGIN
    SELECT 
        g.codigo_grupo,
        c.nombre AS nombre_curso,
        CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
        g.cupo_maximo,
        g.cupo_actual,
        (g.cupo_maximo - g.cupo_actual) AS cupo_disponible,
        ROUND((g.cupo_actual / g.cupo_maximo) * 100, 2) AS porcentaje_ocupacion,
        g.horario,
        g.aula
    FROM grupo g
    JOIN curso c ON g.id_curso = c.id_curso
    JOIN profesor p ON g.id_profesor = p.id_profesor
    WHERE g.periodo = p_periodo
    ORDER BY c.nombre, g.codigo_grupo;
END//

-- Procedimiento para reporte de estudiantes por curso
CREATE PROCEDURE sp_reporte_estudiantes_curso(IN p_id_curso INT)
BEGIN
    SELECT 
        c.nombre AS nombre_curso,
        g.codigo_grupo,
        e.cedula,
        CONCAT(e.nombre, ' ', e.apellido) AS nombre_estudiante,
        e.email,
        m.fecha_matricula,
        m.estado AS estado_matricula,
        m.nota_final
    FROM matricula m
    JOIN estudiante e ON m.id_estudiante = e.id_estudiante
    JOIN grupo g ON m.id_grupo = g.id_grupo
    JOIN curso c ON g.id_curso = c.id_curso
    WHERE c.id_curso = p_id_curso
    ORDER BY g.codigo_grupo, e.apellido, e.nombre;
END//

-- Procedimiento para reporte de rendimiento académico
CREATE PROCEDURE sp_reporte_rendimiento_academico(IN p_periodo VARCHAR(20))
BEGIN
    SELECT 
        c.nombre AS nombre_curso,
        g.codigo_grupo,
        COUNT(m.id_matricula) AS total_estudiantes,
        AVG(m.nota_final) AS promedio_notas,
        MIN(m.nota_final) AS nota_minima,
        MAX(m.nota_final) AS nota_maxima,
        COUNT(CASE WHEN m.nota_final >= 6.0 THEN 1 END) AS aprobados,
        COUNT(CASE WHEN m.nota_final < 6.0 THEN 1 END) AS reprobados
    FROM grupo g
    JOIN curso c ON g.id_curso = c.id_curso
    LEFT JOIN matricula m ON g.id_grupo = m.id_grupo AND m.estado = 'finalizada'
    WHERE g.periodo = p_periodo
    GROUP BY g.id_grupo, c.nombre, g.codigo_grupo
    ORDER BY c.nombre, g.codigo_grupo;
END//

DELIMITER ;

-- =====================================================
-- VERIFICACIÓN DE PROCEDIMIENTOS CREADOS
-- =====================================================
SELECT 'PROCEDIMIENTOS ALMACENADOS CREADOS EXITOSAMENTE' AS mensaje;

-- Mostrar lista de procedimientos creados
SELECT 
    ROUTINE_NAME AS nombre_procedimiento,
    ROUTINE_TYPE AS tipo,
    ROUTINE_DEFINITION AS definicion
FROM information_schema.ROUTINES 
WHERE ROUTINE_SCHEMA = 'sistema_matricula_web' 
AND ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;
