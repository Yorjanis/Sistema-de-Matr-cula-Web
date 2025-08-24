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
