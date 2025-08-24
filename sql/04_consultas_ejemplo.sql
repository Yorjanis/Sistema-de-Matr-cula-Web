-- =====================================================
-- SISTEMA DE MATRÍCULA WEB - CONSULTAS DE EJEMPLO
-- =====================================================
-- Este script contiene consultas SQL de ejemplo para probar
-- el funcionamiento del sistema de matrícula.
-- =====================================================

USE sistema_matricula_web;

-- =====================================================
-- CONSULTAS BÁSICAS DE INFORMACIÓN
-- =====================================================

-- 1. Listar todos los estudiantes activos
SELECT 'CONSULTA 1: Estudiantes activos' AS titulo;
SELECT 
    cedula,
    CONCAT(nombre, ' ', apellido) AS nombre_completo,
    email,
    telefono
FROM estudiante 
WHERE estado = TRUE 
ORDER BY apellido, nombre;

-- 2. Listar todos los profesores con su especialidad
SELECT 'CONSULTA 2: Profesores y especialidades' AS titulo;
SELECT 
    cedula,
    CONCAT(nombre, ' ', apellido) AS nombre_completo,
    especialidad,
    email
FROM profesor 
WHERE estado = TRUE 
ORDER BY especialidad, apellido;

-- 3. Listar todos los cursos disponibles
SELECT 'CONSULTA 3: Cursos disponibles' AS titulo;
SELECT 
    codigo,
    nombre,
    creditos,
    duracion_horas,
    descripcion
FROM curso 
WHERE estado = TRUE 
ORDER BY nombre;

-- =====================================================
-- CONSULTAS DE RELACIONES
-- =====================================================

-- 4. Mostrar grupos con información completa
SELECT 'CONSULTA 4: Grupos con información completa' AS titulo;
SELECT 
    g.codigo_grupo,
    c.nombre AS nombre_curso,
    c.codigo AS codigo_curso,
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    g.horario,
    g.aula,
    g.periodo,
    g.cupo_maximo,
    g.cupo_actual,
    (g.cupo_maximo - g.cupo_actual) AS cupo_disponible
FROM grupo g
JOIN curso c ON g.id_curso = c.id_curso
JOIN profesor p ON g.id_profesor = p.id_profesor
WHERE g.estado = TRUE
ORDER BY c.nombre, g.codigo_grupo;

-- 5. Mostrar matrículas con información completa
SELECT 'CONSULTA 5: Matrículas con información completa' AS titulo;
SELECT 
    m.id_matricula,
    e.cedula AS cedula_estudiante,
    CONCAT(e.nombre, ' ', e.apellido) AS nombre_estudiante,
    c.nombre AS nombre_curso,
    g.codigo_grupo,
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    m.fecha_matricula,
    m.estado AS estado_matricula,
    m.nota_final
FROM matricula m
JOIN estudiante e ON m.id_estudiante = e.id_estudiante
JOIN grupo g ON m.id_grupo = g.id_grupo
JOIN curso c ON g.id_curso = c.id_curso
JOIN profesor p ON g.id_profesor = p.id_profesor
ORDER BY m.fecha_matricula DESC;

-- =====================================================
-- CONSULTAS DE ANÁLISIS
-- =====================================================

-- 6. Contar estudiantes por curso
SELECT 'CONSULTA 6: Total de estudiantes por curso' AS titulo;
SELECT 
    c.nombre AS nombre_curso,
    COUNT(m.id_matricula) AS total_estudiantes
FROM curso c
LEFT JOIN grupo g ON c.id_curso = g.id_curso
LEFT JOIN matricula m ON g.id_grupo = m.id_grupo AND m.estado = 'activa'
WHERE c.estado = TRUE
GROUP BY c.id_curso, c.nombre
ORDER BY total_estudiantes DESC;

-- 7. Contar grupos por profesor
SELECT 'CONSULTA 7: Total de grupos por profesor' AS titulo;
SELECT 
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    p.especialidad,
    COUNT(g.id_grupo) AS total_grupos
FROM profesor p
LEFT JOIN grupo g ON p.id_profesor = g.id_profesor AND g.estado = TRUE
WHERE p.estado = TRUE
GROUP BY p.id_profesor, p.nombre, p.apellido, p.especialidad
ORDER BY total_grupos DESC;

-- 8. Mostrar cupos disponibles por grupo
SELECT 'CONSULTA 8: Cupos disponibles por grupo' AS titulo;
SELECT 
    g.codigo_grupo,
    c.nombre AS nombre_curso,
    g.cupo_maximo,
    g.cupo_actual,
    (g.cupo_maximo - g.cupo_actual) AS cupo_disponible,
    ROUND((g.cupo_actual / g.cupo_maximo) * 100, 2) AS porcentaje_ocupacion
FROM grupo g
JOIN curso c ON g.id_curso = c.id_curso
WHERE g.estado = TRUE
ORDER BY porcentaje_ocupacion DESC;

-- =====================================================
-- CONSULTAS DE FILTROS
-- =====================================================

-- 9. Buscar estudiantes por nombre o apellido
SELECT 'CONSULTA 9: Búsqueda de estudiantes por "González"' AS titulo;
SELECT 
    cedula,
    CONCAT(nombre, ' ', apellido) AS nombre_completo,
    email,
    telefono
FROM estudiante 
WHERE (nombre LIKE '%González%' OR apellido LIKE '%González%')
AND estado = TRUE;

-- 10. Filtrar cursos por número de créditos
SELECT 'CONSULTA 10: Cursos de 4 créditos' AS titulo;
SELECT 
    codigo,
    nombre,
    creditos,
    duracion_horas
FROM curso 
WHERE creditos = 4 AND estado = TRUE
ORDER BY nombre;

-- 11. Filtrar grupos por período
SELECT 'CONSULTA 11: Grupos del período 2025-1' AS titulo;
SELECT 
    g.codigo_grupo,
    c.nombre AS nombre_curso,
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    g.horario,
    g.aula
FROM grupo g
JOIN curso c ON g.id_curso = c.id_curso
JOIN profesor p ON g.id_profesor = p.id_profesor
WHERE g.periodo = '2025-1' AND g.estado = TRUE
ORDER BY c.nombre, g.codigo_grupo;

-- =====================================================
-- CONSULTAS DE ESTADÍSTICAS
-- =====================================================

-- 12. Estadísticas generales del sistema
SELECT 'CONSULTA 12: Estadísticas generales del sistema' AS titulo;
SELECT 
    (SELECT COUNT(*) FROM estudiante WHERE estado = TRUE) AS total_estudiantes_activos,
    (SELECT COUNT(*) FROM profesor WHERE estado = TRUE) AS total_profesores_activos,
    (SELECT COUNT(*) FROM curso WHERE estado = TRUE) AS total_cursos_activos,
    (SELECT COUNT(*) FROM grupo WHERE estado = TRUE) AS total_grupos_activos,
    (SELECT COUNT(*) FROM matricula WHERE estado = 'activa') AS total_matriculas_activas;

-- 13. Promedio de cupos por grupo
SELECT 'CONSULTA 13: Estadísticas de cupos por grupo' AS titulo;
SELECT 
    AVG(cupo_maximo) AS promedio_cupo_maximo,
    AVG(cupo_actual) AS promedio_cupo_actual,
    MIN(cupo_maximo) AS cupo_minimo,
    MAX(cupo_maximo) AS cupo_maximo
FROM grupo 
WHERE estado = TRUE;

-- 14. Distribución de estudiantes por edad
SELECT 'CONSULTA 14: Distribución de estudiantes por edad' AS titulo;
SELECT 
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) < 20 THEN 'Menos de 20'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) < 25 THEN '20-24'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) < 30 THEN '25-29'
        ELSE '30 o más'
    END AS rango_edad,
    COUNT(*) AS cantidad_estudiantes
FROM estudiante 
WHERE estado = TRUE
GROUP BY rango_edad
ORDER BY rango_edad;

-- =====================================================
-- CONSULTAS COMPLEJAS
-- =====================================================

-- 15. Estudiantes que se matricularon en múltiples cursos
SELECT 'CONSULTA 15: Estudiantes con múltiples matrículas' AS titulo;
SELECT 
    e.cedula,
    CONCAT(e.nombre, ' ', e.apellido) AS nombre_estudiante,
    COUNT(m.id_matricula) AS total_matriculas,
    GROUP_CONCAT(DISTINCT c.nombre ORDER BY c.nombre SEPARATOR ', ') AS cursos_matriculados
FROM estudiante e
JOIN matricula m ON e.id_estudiante = m.id_estudiante
JOIN grupo g ON m.id_grupo = g.id_grupo
JOIN curso c ON g.id_curso = c.id_curso
WHERE m.estado = 'activa' AND e.estado = TRUE
GROUP BY e.id_estudiante, e.cedula, e.nombre, e.apellido
HAVING COUNT(m.id_matricula) > 1
ORDER BY total_matriculas DESC;

-- 16. Profesores con mayor carga de trabajo
SELECT 'CONSULTA 16: Profesores con mayor carga de trabajo' AS titulo;
SELECT 
    p.cedula,
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    p.especialidad,
    COUNT(g.id_grupo) AS total_grupos,
    SUM(g.cupo_maximo) AS total_cupos_maximos,
    SUM(g.cupo_actual) AS total_estudiantes_actuales
FROM profesor p
LEFT JOIN grupo g ON p.id_profesor = g.id_profesor AND g.estado = TRUE
WHERE p.estado = TRUE
GROUP BY p.id_profesor, p.cedula, p.nombre, p.apellido, p.especialidad
ORDER BY total_grupos DESC, total_estudiantes_actuales DESC;

-- 17. Cursos más populares (con más estudiantes)
SELECT 'CONSULTA 17: Cursos más populares' AS titulo;
SELECT 
    c.codigo,
    c.nombre,
    c.creditos,
    COUNT(DISTINCT g.id_grupo) AS total_grupos,
    SUM(g.cupo_actual) AS total_estudiantes,
    ROUND(AVG(g.cupo_actual), 2) AS promedio_estudiantes_por_grupo
FROM curso c
LEFT JOIN grupo g ON c.id_curso = g.id_curso AND g.estado = TRUE
LEFT JOIN matricula m ON g.id_grupo = m.id_grupo AND m.estado = 'activa'
WHERE c.estado = TRUE
GROUP BY c.id_curso, c.codigo, c.nombre, c.creditos
ORDER BY total_estudiantes DESC;

-- =====================================================
-- CONSULTAS DE VALIDACIÓN
-- =====================================================

-- 18. Verificar integridad referencial
SELECT 'CONSULTA 18: Verificación de integridad referencial' AS titulo;
SELECT 
    'Matrículas sin estudiante válido' AS tipo_error,
    COUNT(*) AS cantidad
FROM matricula m
LEFT JOIN estudiante e ON m.id_estudiante = e.id_estudiante
WHERE e.id_estudiante IS NULL
UNION ALL
SELECT 
    'Matrículas sin grupo válido' AS tipo_error,
    COUNT(*)
FROM matricula m
LEFT JOIN grupo g ON m.id_grupo = g.id_grupo
WHERE g.id_grupo IS NULL;

-- 19. Verificar restricciones de negocio
SELECT 'CONSULTA 19: Verificación de restricciones de negocio' AS titulo;
SELECT 
    'Grupos con cupo excedido' AS tipo_error,
    COUNT(*) AS cantidad
FROM grupo g
WHERE g.cupo_actual > g.cupo_maximo
UNION ALL
SELECT 
    'Matrículas duplicadas' AS tipo_error,
    COUNT(*) - COUNT(DISTINCT CONCAT(id_estudiante, '-', id_grupo)) AS cantidad
FROM matricula;

-- =====================================================
-- CONSULTAS DE REPORTES
-- =====================================================

-- 20. Reporte de matrículas por período
SELECT 'CONSULTA 20: Reporte de matrículas por período' AS titulo;
SELECT 
    g.periodo,
    c.nombre AS nombre_curso,
    g.codigo_grupo,
    CONCAT(p.nombre, ' ', p.apellido) AS nombre_profesor,
    COUNT(m.id_matricula) AS total_matriculas,
    g.cupo_maximo,
    g.cupo_actual,
    ROUND((g.cupo_actual / g.cupo_maximo) * 100, 2) AS porcentaje_ocupacion
FROM grupo g
JOIN curso c ON g.id_curso = c.id_curso
JOIN profesor p ON g.id_profesor = p.id_profesor
LEFT JOIN matricula m ON g.id_grupo = m.id_grupo AND m.estado = 'activa'
WHERE g.estado = TRUE
GROUP BY g.periodo, c.nombre, g.codigo_grupo, p.nombre, p.apellido, g.cupo_maximo, g.cupo_actual
ORDER BY g.periodo, c.nombre, g.codigo_grupo;

-- =====================================================
-- MENSAJE FINAL
-- =====================================================
SELECT 'CONSULTAS DE EJEMPLO EJECUTADAS EXITOSAMENTE' AS mensaje;
SELECT 'El sistema está funcionando correctamente' AS estado;
