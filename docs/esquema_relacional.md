# Esquema Relacional - Sistema de Matrícula Web

## 1. Conversión del Modelo ER a Esquema Relacional

### 1.1 Principios de Conversión
- **Entidades**: Se convierten directamente en tablas
- **Relaciones 1:N**: Se representan con claves foráneas en el lado N
- **Relaciones N:M**: Se convierten en tablas intermedias (no aplica en este caso)
- **Atributos**: Se convierten en columnas de las tablas

### 1.2 Mapeo de Entidades a Tablas
- ESTUDIANTE → Tabla `estudiante`
- PROFESOR → Tabla `profesor`
- CURSO → Tabla `curso`
- GRUPO → Tabla `grupo`
- MATRICULA → Tabla `matricula`

## 2. Listado de Tablas (Relaciones)

### 2.1 Tabla: ESTUDIANTE
**Descripción**: Almacena la información de todos los estudiantes
**Atributos**:
- `id_estudiante` (PK): INT AUTO_INCREMENT, NOT NULL
- `cedula`: VARCHAR(20), NOT NULL, UNIQUE
- `nombre`: VARCHAR(100), NOT NULL
- `apellido`: VARCHAR(100), NOT NULL
- `fecha_nacimiento`: DATE, NOT NULL
- `email`: VARCHAR(150), NOT NULL, UNIQUE
- `telefono`: VARCHAR(20), NULL
- `direccion`: TEXT, NULL
- `estado`: BOOLEAN DEFAULT TRUE, NOT NULL
- `fecha_creacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP
- `fecha_modificacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP

**Restricciones**:
- PK: `id_estudiante`
- UNIQUE: `cedula`, `email`
- NOT NULL: `id_estudiante`, `cedula`, `nombre`, `apellido`, `fecha_nacimiento`, `email`, `estado`

### 2.2 Tabla: PROFESOR
**Descripción**: Almacena la información de todos los profesores
**Atributos**:
- `id_profesor` (PK): INT AUTO_INCREMENT, NOT NULL
- `cedula`: VARCHAR(20), NOT NULL, UNIQUE
- `nombre`: VARCHAR(100), NOT NULL
- `apellido`: VARCHAR(100), NOT NULL
- `especialidad`: VARCHAR(100), NOT NULL
- `email`: VARCHAR(150), NOT NULL, UNIQUE
- `telefono`: VARCHAR(20), NULL
- `estado`: BOOLEAN DEFAULT TRUE, NOT NULL
- `fecha_creacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP
- `fecha_modificacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP

**Restricciones**:
- PK: `id_profesor`
- UNIQUE: `cedula`, `email`
- NOT NULL: `id_profesor`, `cedula`, `nombre`, `apellido`, `especialidad`, `email`, `estado`

### 2.3 Tabla: CURSO
**Descripción**: Almacena la información de todos los cursos disponibles
**Atributos**:
- `id_curso` (PK): INT AUTO_INCREMENT, NOT NULL
- `codigo`: VARCHAR(20), NOT NULL, UNIQUE
- `nombre`: VARCHAR(200), NOT NULL
- `descripcion`: TEXT, NULL
- `creditos`: INT NOT NULL, CHECK (creditos > 0)
- `duracion_horas`: INT NOT NULL, CHECK (duracion_horas > 0)
- `estado`: BOOLEAN DEFAULT TRUE, NOT NULL
- `fecha_creacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP
- `fecha_modificacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP

**Restricciones**:
- PK: `id_curso`
- UNIQUE: `codigo`
- NOT NULL: `id_curso`, `codigo`, `nombre`, `creditos`, `duracion_horas`, `estado`
- CHECK: `creditos > 0`, `duracion_horas > 0`

### 2.4 Tabla: GRUPO
**Descripción**: Almacena la información de los grupos de cada curso
**Atributos**:
- `id_grupo` (PK): INT AUTO_INCREMENT, NOT NULL
- `id_curso` (FK): INT NOT NULL
- `id_profesor` (FK): INT NOT NULL
- `codigo_grupo`: VARCHAR(20), NOT NULL
- `cupo_maximo`: INT NOT NULL, CHECK (cupo_maximo > 0)
- `cupo_actual`: INT DEFAULT 0, CHECK (cupo_actual >= 0)
- `horario`: VARCHAR(100), NOT NULL
- `aula`: VARCHAR(50), NOT NULL
- `periodo`: VARCHAR(20), NOT NULL
- `estado`: BOOLEAN DEFAULT TRUE, NOT NULL
- `fecha_creacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP
- `fecha_modificacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP

**Restricciones**:
- PK: `id_grupo`
- FK: `id_curso` → `curso(id_curso)`, `id_profesor` → `profesor(id_profesor)`
- UNIQUE: `codigo_grupo`
- NOT NULL: `id_grupo`, `id_curso`, `id_profesor`, `codigo_grupo`, `cupo_maximo`, `horario`, `aula`, `periodo`, `estado`
- CHECK: `cupo_maximo > 0`, `cupo_actual >= 0`

### 2.5 Tabla: MATRICULA
**Descripción**: Almacena la información de las matrículas de estudiantes en grupos
**Atributos**:
- `id_matricula` (PK): INT AUTO_INCREMENT, NOT NULL
- `id_estudiante` (FK): INT NOT NULL
- `id_grupo` (FK): INT NOT NULL
- `fecha_matricula`: DATE NOT NULL
- `estado`: ENUM('activa', 'cancelada', 'finalizada') DEFAULT 'activa', NOT NULL
- `nota_final`: DECIMAL(4,2) NULL, CHECK (nota_final >= 0 AND nota_final <= 10)
- `fecha_creacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP
- `fecha_modificacion`: TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP

**Restricciones**:
- PK: `id_matricula`
- FK: `id_estudiante` → `estudiante(id_estudiante)`, `id_grupo` → `grupo(id_grupo)`
- UNIQUE: `id_estudiante`, `id_grupo` (un estudiante no puede matricularse dos veces en el mismo grupo)
- NOT NULL: `id_matricula`, `id_estudiante`, `id_grupo`, `fecha_matricula`, `estado`
- CHECK: `nota_final >= 0 AND nota_final <= 10`

## 3. Formato de las Tablas

### 3.1 ESTUDIANTE(id_estudiante, cedula, nombre, apellido, fecha_nacimiento, email, telefono, direccion, estado)
→ PK: id_estudiante
→ UNIQUE: cedula, email

### 3.2 PROFESOR(id_profesor, cedula, nombre, apellido, especialidad, email, telefono, estado)
→ PK: id_profesor
→ UNIQUE: cedula, email

### 3.3 CURSO(id_curso, codigo, nombre, descripcion, creditos, duracion_horas, estado)
→ PK: id_curso
→ UNIQUE: codigo

### 3.4 GRUPO(id_grupo, id_curso, id_profesor, codigo_grupo, cupo_maximo, cupo_actual, horario, aula, periodo, estado)
→ PK: id_grupo
→ FK: id_curso → CURSO(id_curso)
→ FK: id_profesor → PROFESOR(id_profesor)
→ UNIQUE: codigo_grupo

### 3.5 MATRICULA(id_matricula, id_estudiante, id_grupo, fecha_matricula, estado, nota_final)
→ PK: id_matricula
→ FK: id_estudiante → ESTUDIANTE(id_estudiante)
→ FK: id_grupo → GRUPO(id_grupo)
→ UNIQUE: id_estudiante, id_grupo

## 4. Cardinalidades Convertidas

### 4.1 Relación 1:N - PROFESOR → GRUPO
- Se representa con la clave foránea `id_profesor` en la tabla GRUPO
- Un profesor puede tener varios grupos, un grupo tiene un solo profesor

### 4.2 Relación 1:N - CURSO → GRUPO
- Se representa con la clave foránea `id_curso` en la tabla GRUPO
- Un curso puede tener varios grupos, un grupo pertenece a un solo curso

### 4.3 Relación 1:N - ESTUDIANTE → MATRICULA
- Se representa con la clave foránea `id_estudiante` en la tabla MATRICULA
- Un estudiante puede tener varias matrículas, una matrícula pertenece a un estudiante

### 4.4 Relación 1:N - GRUPO → MATRICULA
- Se representa con la clave foránea `id_grupo` en la tabla MATRICULA
- Un grupo puede tener varias matrículas, una matrícula pertenece a un grupo

## 5. Normalización

### 5.1 Primera Forma Normal (1FN)
- ✅ Todos los atributos son atómicos
- ✅ No hay grupos repetitivos
- ✅ Cada columna contiene un solo valor

### 5.2 Segunda Forma Normal (2FN)
- ✅ Todas las tablas están en 1FN
- ✅ No hay dependencias parciales
- ✅ Todos los atributos no clave dependen completamente de la clave primaria

### 5.3 Tercera Forma Normal (3FN)
- ✅ Todas las tablas están en 2FN
- ✅ No hay dependencias transitivas
- ✅ Los atributos no clave no dependen de otros atributos no clave

## 6. Índices Recomendados

### 6.1 Índices Primarios
- `estudiante.id_estudiante` (PK)
- `profesor.id_profesor` (PK)
- `curso.id_curso` (PK)
- `grupo.id_grupo` (PK)
- `matricula.id_matricula` (PK)

### 6.2 Índices Únicos
- `estudiante.cedula`
- `estudiante.email`
- `profesor.cedula`
- `profesor.email`
- `curso.codigo`
- `grupo.codigo_grupo`

### 6.3 Índices Secundarios
- `estudiante.nombre`
- `estudiante.apellido`
- `profesor.nombre`
- `profesor.apellido`
- `curso.nombre`
- `grupo.id_curso`
- `grupo.id_profesor`
- `matricula.id_estudiante`
- `matricula.id_grupo`
- `matricula.fecha_matricula`

## 7. Restricciones de Integridad

### 7.1 Restricciones de Dominio
- Fechas válidas
- Emails con formato válido
- Números positivos para créditos y horas
- Notas entre 0 y 10

### 7.2 Restricciones de Entidad
- Claves primarias únicas y no nulas
- Identificadores únicos para cédulas y códigos

### 7.3 Restricciones Referenciales
- Todas las claves foráneas referencian claves primarias existentes
- Eliminación en cascada para dependencias críticas

### 7.4 Restricciones de Negocio
- Un estudiante no puede matricularse dos veces en el mismo grupo
- Un grupo no puede exceder su cupo máximo
- Solo estudiantes y profesores activos pueden participar
