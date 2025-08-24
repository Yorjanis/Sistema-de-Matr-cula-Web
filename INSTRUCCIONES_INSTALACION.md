# Instrucciones de Instalación - Sistema de Matrícula Web

## 📋 Requisitos Previos

### Software Necesario:
- **MySQL** (versión 8.0 o superior) o **MariaDB** (versión 10.5 o superior)
- **Navegador web moderno** (Chrome, Firefox, Safari, Edge)
- **Editor de texto** (opcional, para modificar archivos)

### Hardware Recomendado:
- **RAM**: Mínimo 4GB, recomendado 8GB
- **Almacenamiento**: Mínimo 2GB de espacio libre
- **Procesador**: Mínimo 2 núcleos

## 🚀 Instalación Paso a Paso

### Paso 1: Preparar la Base de Datos

1. **Instalar MySQL/MariaDB**:
   - **Windows**: Descargar e instalar desde [mysql.com](https://dev.mysql.com/downloads/installer/)
   - **macOS**: Usar Homebrew: `brew install mysql`
   - **Linux**: `sudo apt-get install mysql-server` (Ubuntu/Debian)

2. **Iniciar el servicio**:
   - **Windows**: El servicio se inicia automáticamente
   - **macOS**: `brew services start mysql`
   - **Linux**: `sudo systemctl start mysql`

3. **Acceder a MySQL**:
   ```bash
   mysql -u root -p
   ```

### Paso 2: Crear la Base de Datos

1. **Ejecutar el script de creación**:
   ```bash
   mysql -u root -p < sql/01_crear_tablas.sql
   ```

2. **Verificar la creación**:
   ```sql
   SHOW DATABASES;
   USE sistema_matricula_web;
   SHOW TABLES;
   ```

### Paso 3: Insertar Datos de Prueba

1. **Ejecutar el script de datos**:
   ```bash
   mysql -u root -p < sql/02_insertar_datos.sql
   ```

2. **Verificar los datos**:
   ```sql
   SELECT COUNT(*) FROM estudiante;
   SELECT COUNT(*) FROM profesor;
   SELECT COUNT(*) FROM curso;
   SELECT COUNT(*) FROM grupo;
   SELECT COUNT(*) FROM matricula;
   ```

### Paso 4: Crear Procedimientos Almacenados

1. **Ejecutar el script de procedimientos**:
   ```bash
   mysql -u root -p < sql/03_procedimientos_almacenados.sql
   ```

2. **Verificar los procedimientos**:
   ```sql
   SHOW PROCEDURE STATUS WHERE Db = 'sistema_matricula_web';
   ```

### Paso 5: Probar el Sistema

1. **Ejecutar consultas de ejemplo**:
   ```bash
   mysql -u root -p < sql/04_consultas_ejemplo.sql
   ```

## 🌐 Configurar la Aplicación Web

### Opción 1: Servidor Web Local

1. **Instalar servidor web**:
   - **XAMPP** (Windows/macOS/Linux): [apachefriends.org](https://www.apachefriends.org/)
   - **WAMP** (Windows): [wampserver.com](https://www.wampserver.com/)
   - **MAMP** (macOS): [mamp.info](https://www.mamp.info/)

2. **Copiar archivos web**:
   - Copiar la carpeta `web/` al directorio `htdocs/` (XAMPP) o `www/` (WAMP/MAMP)

3. **Acceder a la aplicación**:
   - Abrir navegador y ir a: `http://localhost/sistema-matricula-web/web/`

### Opción 2: Servidor Python Simple

1. **Navegar al directorio web**:
   ```bash
   cd web
   ```

2. **Iniciar servidor Python**:
   ```bash
   # Python 3
   python -m http.server 8000
   
   # Python 2
   python -m SimpleHTTPServer 8000
   ```

3. **Acceder a la aplicación**:
   - Abrir navegador y ir a: `http://localhost:8000`

### Opción 3: Servidor Node.js

1. **Instalar Node.js** desde [nodejs.org](https://nodejs.org/)

2. **Instalar servidor HTTP simple**:
   ```bash
   npm install -g http-server
   ```

3. **Iniciar servidor**:
   ```bash
   cd web
   http-server -p 8000
   ```

4. **Acceder a la aplicación**:
   - Abrir navegador y ir a: `http://localhost:8000`

## 🔧 Configuración de la Base de Datos

### Crear Usuario Dedicado (Recomendado)

1. **Conectarse como root**:
   ```sql
   mysql -u root -p
   ```

2. **Crear usuario y base de datos**:
   ```sql
   CREATE USER 'matricula_user'@'localhost' IDENTIFIED BY 'tu_password_seguro';
   GRANT ALL PRIVILEGES ON sistema_matricula_web.* TO 'matricula_user'@'localhost';
   FLUSH PRIVILEGES;
   ```

3. **Probar conexión**:
   ```bash
   mysql -u matricula_user -p sistema_matricula_web
   ```

### Configurar Variables de Entorno

1. **Crear archivo de configuración**:
   ```bash
   cp config.example.php config.php
   ```

2. **Editar configuración**:
   ```php
   <?php
   define('DB_HOST', 'localhost');
   define('DB_NAME', 'sistema_matricula_web');
   define('DB_USER', 'matricula_user');
   define('DB_PASS', 'tu_password_seguro');
   ?>
   ```

## 📊 Verificación del Sistema

### Verificar Base de Datos

1. **Conectarse a MySQL**:
   ```bash
   mysql -u root -p sistema_matricula_web
   ```

2. **Ejecutar consultas de verificación**:
   ```sql
   -- Verificar tablas creadas
   SHOW TABLES;
   
   -- Verificar datos de estudiantes
   SELECT * FROM estudiante LIMIT 5;
   
   -- Verificar procedimientos almacenados
   SHOW PROCEDURE STATUS;
   
   -- Verificar vistas
   SHOW FULL TABLES WHERE Table_type = 'VIEW';
   ```

### Verificar Aplicación Web

1. **Abrir la aplicación** en el navegador
2. **Navegar por todas las secciones**:
   - Inicio
   - Estudiantes
   - Profesores
   - Cursos
   - Grupos
   - Matrículas
   - Reportes

3. **Probar funcionalidades**:
   - Formularios de registro
   - Búsquedas
   - Generación de reportes

## 🧪 Pruebas del Sistema

### Pruebas de Base de Datos

1. **Insertar nuevo estudiante**:
   ```sql
   CALL sp_insertar_estudiante(
       '1111111111',
       'Pedro',
       'García',
       '2000-01-01',
       'pedro.garcia@email.com',
       '3001111111',
       'Calle Test #123'
   );
   ```

2. **Consultar estudiantes**:
   ```sql
   CALL sp_consultar_estudiantes(NULL, 'Pedro');
   ```

3. **Generar reporte de cupos**:
   ```sql
   CALL sp_reporte_cupos_grupos('2025-1');
   ```

### Pruebas de la Aplicación Web

1. **Registrar nuevo estudiante** usando el formulario
2. **Buscar estudiantes** usando la barra de búsqueda
3. **Generar reportes** desde la sección de reportes
4. **Navegar entre secciones** usando el menú

## 🚨 Solución de Problemas

### Problemas Comunes

1. **Error de conexión a MySQL**:
   - Verificar que el servicio esté ejecutándose
   - Verificar credenciales de usuario
   - Verificar permisos de usuario

2. **Error al ejecutar scripts SQL**:
   - Verificar sintaxis del script
   - Verificar versión de MySQL
   - Verificar permisos de usuario

3. **Aplicación web no carga**:
   - Verificar que el servidor web esté ejecutándose
   - Verificar ruta de archivos
   - Verificar permisos de archivos

4. **Errores de JavaScript**:
   - Abrir consola del navegador (F12)
   - Verificar que todos los archivos se carguen
   - Verificar compatibilidad del navegador

### Logs y Debugging

1. **Logs de MySQL**:
   ```bash
   # Ver logs de error
   sudo tail -f /var/log/mysql/error.log
   
   # Ver logs generales
   sudo tail -f /var/log/mysql/mysql.log
   ```

2. **Logs del servidor web**:
   - **XAMPP**: `xampp/apache/logs/error.log`
   - **WAMP**: `wamp/logs/apache_error.log`
   - **MAMP**: `MAMP/logs/apache_error.log`

## 🔒 Seguridad

### Recomendaciones de Seguridad

1. **Cambiar contraseñas por defecto**
2. **Usar usuario dedicado** en lugar de root
3. **Limitar permisos** del usuario de base de datos
4. **Configurar firewall** si es necesario
5. **Mantener actualizado** el software

### Configuración de Firewall

1. **Windows**:
   - Configurar Windows Defender Firewall
   - Permitir MySQL en puerto 3306

2. **macOS**:
   - Configurar Firewall del sistema
   - Permitir conexiones MySQL

3. **Linux**:
   ```bash
   sudo ufw allow 3306
   sudo ufw enable
   ```

## 📚 Recursos Adicionales

### Documentación
- **MySQL**: [dev.mysql.com/doc](https://dev.mysql.com/doc/)
- **MariaDB**: [mariadb.com/kb](https://mariadb.com/kb/)

### Herramientas de Administración
- **MySQL Workbench**: Cliente gráfico oficial
- **phpMyAdmin**: Interfaz web para administración
- **DBeaver**: Cliente universal de base de datos

### Comunidad y Soporte
- **Stack Overflow**: [stackoverflow.com](https://stackoverflow.com/)
- **Foros de MySQL**: [forums.mysql.com](https://forums.mysql.com/)
- **GitHub Issues**: Para reportar problemas del proyecto

## ✅ Checklist de Instalación

- [ ] MySQL/MariaDB instalado y ejecutándose
- [ ] Base de datos `sistema_matricula_web` creada
- [ ] Tablas creadas correctamente
- [ ] Datos de prueba insertados
- [ ] Procedimientos almacenados creados
- [ ] Aplicación web accesible
- [ ] Todas las funcionalidades probadas
- [ ] Reportes funcionando correctamente
- [ ] Usuario de base de datos configurado
- [ ] Seguridad básica implementada

## 🎯 Próximos Pasos

1. **Personalizar el sistema** según necesidades específicas
2. **Implementar autenticación** de usuarios
3. **Agregar más funcionalidades** como gestión de notas
4. **Implementar backup automático** de la base de datos
5. **Desplegar en servidor de producción** si es necesario

---

**¡El Sistema de Matrícula Web está listo para usar!** 🎉

Si tienes alguna pregunta o encuentras problemas durante la instalación, consulta la sección de solución de problemas o contacta al equipo de desarrollo.
