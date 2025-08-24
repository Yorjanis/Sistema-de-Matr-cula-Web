// =====================================================
// SISTEMA DE MATRÍCULA WEB - JAVASCRIPT
// =====================================================

// Datos de ejemplo para la demostración
const datosEjemplo = {
    estudiantes: [
        { id: 1, cedula: '1234567890', nombre: 'María', apellido: 'González', email: 'maria.gonzalez@email.com', telefono: '3001234567', estado: 'Activo' },
        { id: 2, cedula: '2345678901', nombre: 'Juan', apellido: 'Rodríguez', email: 'juan.rodriguez@email.com', telefono: '3002345678', estado: 'Activo' },
        { id: 3, cedula: '3456789012', nombre: 'Ana', apellido: 'López', email: 'ana.lopez@email.com', telefono: '3003456789', estado: 'Activo' },
        { id: 4, cedula: '4567890123', nombre: 'Carlos', apellido: 'Martínez', email: 'carlos.martinez@email.com', telefono: '3004567890', estado: 'Activo' },
        { id: 5, cedula: '5678901234', nombre: 'Laura', apellido: 'Hernández', email: 'laura.hernandez@email.com', telefono: '3005678901', estado: 'Activo' }
    ],
    profesores: [
        { id: 1, cedula: '9876543210', nombre: 'Dr. Roberto', apellido: 'Silva', especialidad: 'Matemáticas', email: 'roberto.silva@universidad.edu.co', estado: 'Activo' },
        { id: 2, cedula: '8765432109', nombre: 'Dra. Carmen', apellido: 'Vargas', especialidad: 'Física', email: 'carmen.vargas@universidad.edu.co', estado: 'Activo' },
        { id: 3, cedula: '7654321098', nombre: 'Dr. Alberto', apellido: 'Mendoza', especialidad: 'Química', email: 'alberto.mendoza@universidad.edu.co', estado: 'Activo' },
        { id: 4, cedula: '6543210987', nombre: 'Dra. Patricia', apellido: 'Rojas', especialidad: 'Biología', email: 'patricia.rojas@universidad.edu.co', estado: 'Activo' },
        { id: 5, cedula: '5432109876', nombre: 'Dr. Fernando', apellido: 'Castro', especialidad: 'Historia', email: 'fernando.castro@universidad.edu.co', estado: 'Activo' }
    ],
    cursos: [
        { id: 1, codigo: 'MAT101', nombre: 'Cálculo Diferencial', creditos: 4, duracion: '64 horas', estado: 'Activo' },
        { id: 2, codigo: 'MAT102', nombre: 'Cálculo Integral', creditos: 4, duracion: '64 horas', estado: 'Activo' },
        { id: 3, codigo: 'FIS101', nombre: 'Física Mecánica', creditos: 3, duracion: '48 horas', estado: 'Activo' },
        { id: 4, codigo: 'FIS102', nombre: 'Física Eléctrica', creditos: 3, duracion: '48 horas', estado: 'Activo' },
        { id: 5, codigo: 'QUI101', nombre: 'Química General', creditos: 3, duracion: '48 horas', estado: 'Activo' }
    ],
    grupos: [
        { id: 1, codigo: 'MAT101-001', curso: 'Cálculo Diferencial', profesor: 'Dr. Roberto Silva', horario: 'Lunes y Miércoles 8:00-10:00', aula: 'Aula 101', cupo: '25/25', estado: 'Activo' },
        { id: 2, codigo: 'MAT101-002', curso: 'Cálculo Diferencial', profesor: 'Dr. Roberto Silva', horario: 'Martes y Jueves 14:00-16:00', aula: 'Aula 102', cupo: '20/25', estado: 'Activo' },
        { id: 3, codigo: 'FIS101-001', curso: 'Física Mecánica', profesor: 'Dra. Carmen Vargas', horario: 'Martes y Jueves 8:00-10:00', aula: 'Laboratorio Física 1', cupo: '30/30', estado: 'Activo' },
        { id: 4, codigo: 'QUI101-001', curso: 'Química General', profesor: 'Dr. Alberto Mendoza', horario: 'Lunes y Miércoles 14:00-16:00', aula: 'Laboratorio Química 1', cupo: '18/25', estado: 'Activo' }
    ],
    matriculas: [
        { id: 1, estudiante: 'María González', curso: 'Cálculo Diferencial', grupo: 'MAT101-001', profesor: 'Dr. Roberto Silva', fecha: '2025-01-15', estado: 'Activa', nota: '-' },
        { id: 2, estudiante: 'Juan Rodríguez', curso: 'Cálculo Diferencial', grupo: 'MAT101-001', profesor: 'Dr. Roberto Silva', fecha: '2025-01-16', estado: 'Activa', nota: '-' },
        { id: 3, estudiante: 'Ana López', curso: 'Física Mecánica', grupo: 'FIS101-001', profesor: 'Dra. Carmen Vargas', fecha: '2025-01-17', estado: 'Activa', nota: '-' },
        { id: 4, estudiante: 'Carlos Martínez', curso: 'Química General', grupo: 'QUI101-001', profesor: 'Dr. Alberto Mendoza', fecha: '2025-01-18', estado: 'Activa', nota: '-' }
    ]
};

// Función para inicializar la aplicación
function inicializarAplicacion() {
    console.log('Inicializando Sistema de Matrícula Web...');
    
    // Configurar navegación
    configurarNavegacion();
    
    // Cargar datos en las tablas
    cargarDatosEstudiantes();
    cargarDatosProfesores();
    cargarDatosCursos();
    cargarDatosGrupos();
    cargarDatosMatriculas();
    
    // Configurar formularios
    configurarFormularios();
    
    // Configurar búsquedas
    configurarBusquedas();
    
    console.log('Aplicación inicializada correctamente');
}

// Configurar navegación entre secciones
function configurarNavegacion() {
    const navLinks = document.querySelectorAll('.nav-link');
    const sections = document.querySelectorAll('.section');
    
    navLinks.forEach(link => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            
            // Remover clase active de todos los enlaces
            navLinks.forEach(l => l.classList.remove('active'));
            
            // Agregar clase active al enlace clickeado
            link.classList.add('active');
            
            // Ocultar todas las secciones
            sections.forEach(section => section.classList.remove('active'));
            
            // Mostrar la sección correspondiente
            const targetId = link.getAttribute('href').substring(1);
            const targetSection = document.getElementById(targetId);
            if (targetSection) {
                targetSection.classList.add('active');
            }
        });
    });
}

// Cargar datos de estudiantes en la tabla
function cargarDatosEstudiantes() {
    const tbody = document.getElementById('estudiantesTableBody');
    if (!tbody) return;
    
    tbody.innerHTML = '';
    
    datosEjemplo.estudiantes.forEach(estudiante => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${estudiante.cedula}</td>
            <td>${estudiante.nombre} ${estudiante.apellido}</td>
            <td>${estudiante.email}</td>
            <td>${estudiante.telefono}</td>
            <td><span class="status-active">${estudiante.estado}</span></td>
            <td>
                <button class="btn btn-secondary" onclick="editarEstudiante(${estudiante.id})">Editar</button>
                <button class="btn btn-secondary" onclick="eliminarEstudiante(${estudiante.id})">Eliminar</button>
            </td>
        `;
        tbody.appendChild(row);
    });
}

// Cargar datos de profesores en la tabla
function cargarDatosProfesores() {
    const tbody = document.getElementById('profesoresTableBody');
    if (!tbody) return;
    
    tbody.innerHTML = '';
    
    datosEjemplo.profesores.forEach(profesor => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${profesor.cedula}</td>
            <td>${profesor.nombre} ${profesor.apellido}</td>
            <td>${profesor.especialidad}</td>
            <td>${profesor.email}</td>
            <td><span class="status-active">${profesor.estado}</span></td>
        `;
        tbody.appendChild(row);
    });
}

// Cargar datos de cursos en la tabla
function cargarDatosCursos() {
    const tbody = document.getElementById('cursosTableBody');
    if (!tbody) return;
    
    tbody.innerHTML = '';
    
    datosEjemplo.cursos.forEach(curso => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${curso.codigo}</td>
            <td>${curso.nombre}</td>
            <td>${curso.creditos}</td>
            <td>${curso.duracion}</td>
            <td><span class="status-active">${curso.estado}</span></td>
        `;
        tbody.appendChild(row);
    });
}

// Cargar datos de grupos en la tabla
function cargarDatosGrupos() {
    const tbody = document.getElementById('gruposTableBody');
    if (!tbody) return;
    
    tbody.innerHTML = '';
    
    datosEjemplo.grupos.forEach(grupo => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${grupo.codigo}</td>
            <td>${grupo.curso}</td>
            <td>${grupo.profesor}</td>
            <td>${grupo.horario}</td>
            <td>${grupo.aula}</td>
            <td>${grupo.cupo}</td>
            <td><span class="status-active">${grupo.estado}</span></td>
        `;
        tbody.appendChild(row);
    });
}

// Cargar datos de matrículas en la tabla
function cargarDatosMatriculas() {
    const tbody = document.getElementById('matriculasTableBody');
    if (!tbody) return;
    
    tbody.innerHTML = '';
    
    datosEjemplo.matriculas.forEach(matricula => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>${matricula.id}</td>
            <td>${matricula.estudiante}</td>
            <td>${matricula.curso}</td>
            <td>${matricula.grupo}</td>
            <td>${matricula.profesor}</td>
            <td>${matricula.fecha}</td>
            <td><span class="status-active">${matricula.estado}</span></td>
            <td>${matricula.nota}</td>
        `;
        tbody.appendChild(row);
    });
}

// Configurar formularios
function configurarFormularios() {
    // Formulario de estudiantes
    const estudianteForm = document.getElementById('estudianteForm');
    if (estudianteForm) {
        estudianteForm.addEventListener('submit', (e) => {
            e.preventDefault();
            registrarEstudiante();
        });
    }
    
    // Formulario de profesores
    const profesorForm = document.getElementById('profesorForm');
    if (profesorForm) {
        profesorForm.addEventListener('submit', (e) => {
            e.preventDefault();
            registrarProfesor();
        });
    }
    
    // Formulario de cursos
    const cursoForm = document.getElementById('cursoForm');
    if (cursoForm) {
        cursoForm.addEventListener('submit', (e) => {
            e.preventDefault();
            registrarCurso();
        });
    }
    
    // Formulario de grupos
    const grupoForm = document.getElementById('grupoForm');
    if (grupoForm) {
        grupoForm.addEventListener('submit', (e) => {
            e.preventDefault();
            crearGrupo();
        });
    }
    
    // Formulario de matrículas
    const matriculaForm = document.getElementById('matriculaForm');
    if (matriculaForm) {
        matriculaForm.addEventListener('submit', (e) => {
            e.preventDefault();
            realizarMatricula();
        });
    }
}

// Configurar búsquedas
function configurarBusquedas() {
    const buscarEstudiante = document.getElementById('buscarEstudiante');
    if (buscarEstudiante) {
        buscarEstudiante.addEventListener('input', (e) => {
            const busqueda = e.target.value.toLowerCase();
            filtrarEstudiantes(busqueda);
        });
    }
}

// Funciones para formularios
function registrarEstudiante() {
    const formData = new FormData(document.getElementById('estudianteForm'));
    const estudiante = {
        cedula: formData.get('cedula'),
        nombre: formData.get('nombre'),
        apellido: formData.get('apellido'),
        email: formData.get('email'),
        telefono: formData.get('telefono')
    };
    
    // Validar datos
    if (!estudiante.cedula || !estudiante.nombre || !estudiante.apellido || !estudiante.email) {
        mostrarMensaje('Por favor complete todos los campos obligatorios', 'error');
        return;
    }
    
    // Simular registro exitoso
    mostrarMensaje('Estudiante registrado exitosamente', 'success');
    document.getElementById('estudianteForm').reset();
    
    // Recargar tabla
    setTimeout(() => {
        cargarDatosEstudiantes();
    }, 1000);
}

function registrarProfesor() {
    const formData = new FormData(document.getElementById('profesorForm'));
    const profesor = {
        cedula: formData.get('cedula'),
        nombre: formData.get('nombre'),
        apellido: formData.get('apellido'),
        especialidad: formData.get('especialidad'),
        email: formData.get('email'),
        telefono: formData.get('telefono')
    };
    
    if (!profesor.cedula || !profesor.nombre || !profesor.apellido || !profesor.especialidad || !profesor.email) {
        mostrarMensaje('Por favor complete todos los campos obligatorios', 'error');
        return;
    }
    
    mostrarMensaje('Profesor registrado exitosamente', 'success');
    document.getElementById('profesorForm').reset();
    
    setTimeout(() => {
        cargarDatosProfesores();
    }, 1000);
}

function registrarCurso() {
    const formData = new FormData(document.getElementById('cursoForm'));
    const curso = {
        codigo: formData.get('codigo'),
        nombre: formData.get('nombre'),
        creditos: formData.get('creditos'),
        duracion: formData.get('duracionHoras') + ' horas',
        descripcion: formData.get('descripcion')
    };
    
    if (!curso.codigo || !curso.nombre || !curso.creditos || !curso.duracion) {
        mostrarMensaje('Por favor complete todos los campos obligatorios', 'error');
        return;
    }
    
    mostrarMensaje('Curso registrado exitosamente', 'success');
    document.getElementById('cursoForm').reset();
    
    setTimeout(() => {
        cargarDatosCursos();
    }, 1000);
}

function crearGrupo() {
    const formData = new FormData(document.getElementById('grupoForm'));
    const grupo = {
        curso: formData.get('id_curso'),
        profesor: formData.get('id_profesor'),
        codigo: formData.get('codigo_grupo'),
        cupo: formData.get('cupo_maximo'),
        horario: formData.get('horario'),
        aula: formData.get('aula'),
        periodo: formData.get('periodo')
    };
    
    if (!grupo.curso || !grupo.profesor || !grupo.codigo || !grupo.cupo || !grupo.horario || !grupo.aula || !grupo.periodo) {
        mostrarMensaje('Por favor complete todos los campos obligatorios', 'error');
        return;
    }
    
    mostrarMensaje('Grupo creado exitosamente', 'success');
    document.getElementById('grupoForm').reset();
    
    setTimeout(() => {
        cargarDatosGrupos();
    }, 1000);
}

function realizarMatricula() {
    const formData = new FormData(document.getElementById('matriculaForm'));
    const matricula = {
        estudiante: formData.get('id_estudiante'),
        grupo: formData.get('id_grupo'),
        fecha: formData.get('fecha_matricula')
    };
    
    if (!matricula.estudiante || !matricula.grupo || !matricula.fecha) {
        mostrarMensaje('Por favor complete todos los campos obligatorios', 'error');
        return;
    }
    
    mostrarMensaje('Matrícula realizada exitosamente', 'success');
    document.getElementById('matriculaForm').reset();
    
    setTimeout(() => {
        cargarDatosMatriculas();
    }, 1000);
}

// Funciones de búsqueda y filtrado
function filtrarEstudiantes(busqueda) {
    const tbody = document.getElementById('estudiantesTableBody');
    if (!tbody) return;
    
    const filas = tbody.querySelectorAll('tr');
    
    filas.forEach(fila => {
        const texto = fila.textContent.toLowerCase();
        if (texto.includes(busqueda)) {
            fila.style.display = '';
        } else {
            fila.style.display = 'none';
        }
    });
}

// Funciones de reportes
function generarReporteCupos() {
    const output = document.getElementById('reportOutput');
    if (!output) return;
    
    let html = '<h4>Reporte de Cupos por Grupo</h4>';
    html += '<table class="data-table">';
    html += '<thead><tr><th>Grupo</th><th>Curso</th><th>Profesor</th><th>Cupo</th><th>Ocupación</th></tr></thead><tbody>';
    
    datosEjemplo.grupos.forEach(grupo => {
        const [ocupados, total] = grupo.cupo.split('/');
        const porcentaje = Math.round((ocupados / total) * 100);
        const color = porcentaje >= 90 ? 'red' : porcentaje >= 70 ? 'orange' : 'green';
        
        html += `<tr>
            <td>${grupo.codigo}</td>
            <td>${grupo.curso}</td>
            <td>${grupo.profesor}</td>
            <td>${grupo.cupo}</td>
            <td style="color: ${color}">${porcentaje}%</td>
        </tr>`;
    });
    
    html += '</tbody></table>';
    output.innerHTML = html;
}

function generarReporteEstudiantes() {
    const output = document.getElementById('reportOutput');
    if (!output) return;
    
    let html = '<h4>Reporte de Estudiantes por Curso</h4>';
    html += '<table class="data-table">';
    html += '<thead><tr><th>Curso</th><th>Total Estudiantes</th><th>Estudiantes</th></tr></thead><tbody>';
    
    const cursosUnicos = [...new Set(datosEjemplo.matriculas.map(m => m.curso))];
    
    cursosUnicos.forEach(curso => {
        const estudiantes = datosEjemplo.matriculas.filter(m => m.curso === curso);
        html += `<tr>
            <td>${curso}</td>
            <td>${estudiantes.length}</td>
            <td>${estudiantes.map(e => e.estudiante).join(', ')}</td>
        </tr>`;
    });
    
    html += '</tbody></table>';
    output.innerHTML = html;
}

function generarReporteRendimiento() {
    const output = document.getElementById('reportOutput');
    if (!output) return;
    
    let html = '<h4>Reporte de Rendimiento Académico</h4>';
    html += '<p>Este reporte mostraría las notas y estadísticas de rendimiento por curso.</p>';
    html += '<p>Para una implementación completa, se conectaría con la base de datos real.</p>';
    
    output.innerHTML = html;
}

function generarEstadisticasGenerales() {
    const output = document.getElementById('reportOutput');
    if (!output) return;
    
    let html = '<h4>Estadísticas Generales del Sistema</h4>';
    html += '<div class="stats-grid">';
    html += `<div class="stat-item"><span class="stat-number">${datosEjemplo.estudiantes.length}</span><span class="stat-label">Estudiantes</span></div>`;
    html += `<div class="stat-item"><span class="stat-number">${datosEjemplo.profesores.length}</span><span class="stat-label">Profesores</span></div>`;
    html += `<div class="stat-item"><span class="stat-number">${datosEjemplo.cursos.length}</span><span class="stat-label">Cursos</span></div>`;
    html += `<div class="stat-item"><span class="stat-number">${datosEjemplo.grupos.length}</span><span class="stat-label">Grupos</span></div>`;
    html += `<div class="stat-item"><span class="stat-number">${datosEjemplo.matriculas.length}</span><span class="stat-label">Matrículas</span></div>`;
    html += '</div>';
    
    output.innerHTML = html;
}

// Funciones de utilidad
function mostrarMensaje(texto, tipo = 'info') {
    // Crear elemento de mensaje
    const mensaje = document.createElement('div');
    mensaje.className = `message ${tipo}`;
    mensaje.textContent = texto;
    
    // Insertar al inicio del contenido principal
    const mainContent = document.querySelector('.main-content .container');
    if (mainContent) {
        mainContent.insertBefore(mensaje, mainContent.firstChild);
        
        // Remover mensaje después de 5 segundos
        setTimeout(() => {
            mensaje.remove();
        }, 5000);
    }
}

function editarEstudiante(id) {
    mostrarMensaje(`Función de edición para estudiante ID: ${id}`, 'info');
}

function eliminarEstudiante(id) {
    if (confirm('¿Está seguro de que desea eliminar este estudiante?')) {
        mostrarMensaje(`Estudiante ID: ${id} eliminado`, 'success');
        // Aquí se implementaría la lógica real de eliminación
    }
}

// Función para poblar selectores
function poblarSelectores() {
    // Poblar selector de cursos en grupos
    const cursoGrupo = document.getElementById('cursoGrupo');
    if (cursoGrupo) {
        datosEjemplo.cursos.forEach(curso => {
            const option = document.createElement('option');
            option.value = curso.id;
            option.textContent = `${curso.codigo} - ${curso.nombre}`;
            cursoGrupo.appendChild(option);
        });
    }
    
    // Poblar selector de profesores en grupos
    const profesorGrupo = document.getElementById('profesorGrupo');
    if (profesorGrupo) {
        datosEjemplo.profesores.forEach(profesor => {
            const option = document.createElement('option');
            option.value = profesor.id;
            option.textContent = `${profesor.nombre} ${profesor.apellido} - ${profesor.especialidad}`;
            profesorGrupo.appendChild(option);
        });
    }
    
    // Poblar selector de estudiantes en matrículas
    const estudianteMatricula = document.getElementById('estudianteMatricula');
    if (estudianteMatricula) {
        datosEjemplo.estudiantes.forEach(estudiante => {
            const option = document.createElement('option');
            option.value = estudiante.id;
            option.textContent = `${estudiante.nombre} ${estudiante.apellido} - ${estudiante.cedula}`;
            estudianteMatricula.appendChild(option);
        });
    }
    
    // Poblar selector de grupos en matrículas
    const grupoMatricula = document.getElementById('grupoMatricula');
    if (grupoMatricula) {
        datosEjemplo.grupos.forEach(grupo => {
            const option = document.createElement('option');
            option.value = grupo.id;
            option.textContent = `${grupo.codigo} - ${grupo.curso} (${grupo.profesor})`;
            grupoMatricula.appendChild(option);
        });
    }
}

// Inicializar aplicación cuando el DOM esté listo
document.addEventListener('DOMContentLoaded', () => {
    inicializarAplicacion();
    poblarSelectores();
});

// Exportar funciones para uso global
window.generarReporteCupos = generarReporteCupos;
window.generarReporteEstudiantes = generarReporteEstudiantes;
window.generarReporteRendimiento = generarReporteRendimiento;
window.generarEstadisticasGenerales = generarEstadisticasGenerales;
window.editarEstudiante = editarEstudiante;
window.eliminarEstudiante = eliminarEstudiante;
