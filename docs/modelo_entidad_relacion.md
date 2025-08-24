# Modelo Entidad-Relación (ER) - Sistema de Matrícula Web

## 1. Análisis del Proceso de Matrícula

### Flujo del Proceso:
1. **Registro de Estudiantes**: Se registran los datos personales y académicos de los estudiantes
2. **Registro de Profesores**: Se registran los datos de los profesores y su especialización
3. **Registro de Cursos**: Se definen los cursos disponibles con sus características
4. **Creación de Grupos**: Se crean grupos para cada curso con un profesor asignado
5. **Proceso de Matrícula**: Los estudiantes se matriculan en grupos específicos
6. **Gestión Académica**: Seguimiento del rendimiento y asistencia

## 2. Identificación de Entidades

### 2.1 Entidad: ESTUDIANTE
**Descripción**: Representa a cada estudiante de la institución
**Atributos**:
- `id_estudiante` (PK): Identificador único del estudiante
- `cedula`: Número de identificación único
- `nombre`: Nombre completo del estudiante
- `apellido`: Apellido del estudiante
- `fecha_nacimiento`: Fecha de nacimiento
- `email`: Correo electrónico
- `telefono`: Número telefónico
- `direccion`: Dirección de residencia
- `estado`: Estado activo/inactivo del estudiante

### 2.2 Entidad: PROFESOR
**Descripción**: Representa a cada profesor de la institución
**Atributos**:
- `id_profesor` (PK): Identificador único del profesor
- `cedula`: Número de identificación único
- `nombre`: Nombre completo del profesor
- `apellido`: Apellido del profesor
- `especialidad`: Área de especialización
- `email`: Correo electrónico
- `telefono`: Número telefónico
- `estado`: Estado activo/inactivo del profesor

### 2.3 Entidad: CURSO
**Descripción**: Representa cada curso disponible en la institución
**Atributos**:
- `id_curso` (PK): Identificador único del curso
- `codigo`: Código único del curso
- `nombre`: Nombre del curso
- `descripcion`: Descripción detallada del curso
- `creditos`: Número de créditos académicos
- `duracion_horas`: Duración en horas
- `estado`: Estado activo/inactivo del curso

### 2.4 Entidad: GRUPO
**Descripción**: Representa un grupo específico de un curso con un profesor asignado
**Atributos**:
- `id_grupo` (PK): Identificador único del grupo
- `id_curso` (FK): Referencia al curso
- `id_profesor` (FK): Referencia al profesor
- `codigo_grupo`: Código único del grupo
- `cupo_maximo`: Número máximo de estudiantes
- `cupo_actual`: Número actual de estudiantes matriculados
- `horario`: Horario de clases
- `aula`: Aula asignada
- `periodo`: Período académico
- `estado`: Estado activo/inactivo del grupo

### 2.5 Entidad: MATRICULA
**Descripción**: Representa la matrícula de un estudiante en un grupo específico
**Atributos**:
- `id_matricula` (PK): Identificador único de la matrícula
- `id_estudiante` (FK): Referencia al estudiante
- `id_grupo` (FK): Referencia al grupo
- `fecha_matricula`: Fecha de realización de la matrícula
- `estado`: Estado de la matrícula (activa, cancelada, finalizada)
- `nota_final`: Nota final del estudiante en el curso

## 3. Identificación de Relaciones

### 3.1 Relación: PROFESOR - GRUPO
- **Tipo**: 1:N (Un profesor puede tener varios grupos, un grupo tiene un solo profesor)
- **Descripción**: Un profesor puede estar asignado a varios grupos, pero cada grupo tiene un solo profesor

### 3.2 Relación: CURSO - GRUPO
- **Tipo**: 1:N (Un curso puede tener varios grupos, un grupo pertenece a un solo curso)
- **Descripción**: Un curso puede tener múltiples grupos, pero cada grupo pertenece a un solo curso

### 3.3 Relación: ESTUDIANTE - MATRICULA
- **Tipo**: 1:N (Un estudiante puede tener varias matrículas, una matrícula pertenece a un estudiante)
- **Descripción**: Un estudiante puede matricularse en varios grupos, pero cada matrícula pertenece a un solo estudiante

### 3.4 Relación: GRUPO - MATRICULA
- **Tipo**: 1:N (Un grupo puede tener varias matrículas, una matrícula pertenece a un grupo)
- **Descripción**: Un grupo puede tener varios estudiantes matriculados, pero cada matrícula pertenece a un solo grupo

## 4. Diagrama Entidad-Relación

```mermaid
erDiagram
    ESTUDIANTE {
        int id_estudiante PK
        varchar cedula
        varchar nombre
        varchar apellido
        date fecha_nacimiento
        varchar email
        varchar telefono
        varchar direccion
        boolean estado
    }
    
    PROFESOR {
        int id_profesor PK
        varchar cedula
        varchar nombre
        varchar apellido
        varchar especialidad
        varchar email
        varchar telefono
        boolean estado
    }
    
    CURSO {
        int id_curso PK
        varchar codigo
        varchar nombre
        text descripcion
        int creditos
        int duracion_horas
        boolean estado
    }
    
    GRUPO {
        int id_grupo PK
        int id_curso FK
        int id_profesor FK
        varchar codigo_grupo
        int cupo_maximo
        int cupo_actual
        varchar horario
        varchar aula
        varchar periodo
        boolean estado
    }
    
    MATRICULA {
        int id_matricula PK
        int id_estudiante FK
        int id_grupo FK
        date fecha_matricula
        varchar estado
        decimal nota_final
    }
    
    PROFESOR ||--o{ GRUPO : "imparte"
    CURSO ||--o{ GRUPO : "tiene"
    ESTUDIANTE ||--o{ MATRICULA : "se_matricula"
    GRUPO ||--o{ MATRICULA : "contiene"
```

## 5. Análisis de Cardinalidades

### 5.1 Relaciones 1:N
- **PROFESOR → GRUPO**: Un profesor puede impartir varios grupos
- **CURSO → GRUPO**: Un curso puede tener varios grupos
- **ESTUDIANTE → MATRICULA**: Un estudiante puede tener varias matrículas
- **GRUPO → MATRICULA**: Un grupo puede tener varias matrículas

### 5.2 Restricciones de Negocio
- Un estudiante no puede matricularse dos veces en el mismo grupo
- Un grupo no puede exceder su cupo máximo
- Un profesor no puede estar asignado a grupos que se solapen en horario
- Un estudiante no puede matricularse en grupos que se solapen en horario

## 6. Consideraciones de Diseño

### 6.1 Normalización
- **1FN**: Todos los atributos son atómicos
- **2FN**: No hay dependencias parciales
- **3FN**: No hay dependencias transitivas

### 6.2 Integridad Referencial
- Todas las claves foráneas tienen restricciones de integridad
- Se implementan reglas de eliminación en cascada donde sea apropiado

### 6.3 Seguridad y Auditoría
- Se registran fechas de creación y modificación
- Se mantiene historial de cambios en estados
- Se implementan restricciones de acceso según roles
