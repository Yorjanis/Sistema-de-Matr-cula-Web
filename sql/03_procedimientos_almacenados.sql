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
