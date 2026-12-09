DROP TABLE IF EXISTS recibos;
DROP TABLE IF EXISTS accesos;
DROP TABLE IF EXISTS reservas;
DROP TABLE IF EXISTS clasesColectivas;
DROP TABLE IF EXISTS averias;
DROP TABLE IF EXISTS maquinas;
DROP TABLE IF EXISTS personalMantenimiento;
DROP TABLE IF EXISTS monitores;
DROP TABLE IF EXISTS trabajadores;
DROP TABLE IF EXISTS administradores;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS tarifas;
DROP TABLE IF EXISTS usuarios;

CREATE TABLE usuarios (
	id INT PRIMARY KEY AUTO_INCREMENT,
	dni VARCHAR(9) UNIQUE NOT NULL,
	nombre VARCHAR(255) NOT NULL,
	apellidos VARCHAR(255) NOT NULL,
	telefono INT UNIQUE NOT NULL,
	email VARCHAR(255) UNIQUE NOT NULL,
	fechaNacimiento DATE NOT NULL,
	direccion VARCHAR(255) NOT NULL
	);

CREATE TABLE tarifas (
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombreTarifa VARCHAR(20) UNIQUE NOT NULL,
	precio DOUBLE(10,2) NOT NULL CHECK(precio >= 0),
	periodicidad VARCHAR(20) NOT NULL,
	incluyeClasesColectivas BOOL NOT NULL
	);

CREATE TABLE clientes (
	id INT PRIMARY KEY AUTO_INCREMENT,
	usuarioId INT UNIQUE NOT NULL,
	tarifaId INT NOT NULL,
	estado ENUM('ALTA', 'BAJA', 'SUSPENDIDO') NOT NULL,
	codigoLlavero VARCHAR(255) UNIQUE NOT NULL,
	iban VARCHAR(255),
	FOREIGN KEY (usuarioId) REFERENCES usuarios(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	FOREIGN KEY (tarifaId) REFERENCES tarifas(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
	);

CREATE TABLE administradores (
	id INT PRIMARY KEY AUTO_INCREMENT,
	usuarioId INT UNIQUE NOT NULL,
	FOREIGN KEY (usuarioId) REFERENCES usuarios(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
	);

CREATE TABLE trabajadores (
	id INT PRIMARY KEY AUTO_INCREMENT,
	usuarioId INT UNIQUE NOT NULL,
	nuss VARCHAR(15) UNIQUE NOT NULL,
	salarioBase DECIMAL(10, 2) NOT NULL CHECK(salarioBase > 0),
	turnoTrabajo ENUM('MAÑANA', 'TARDE', 'NOCHE') NOT NULL,
	iban VARCHAR(255) NOT NULL,
	FOREIGN KEY (usuarioId) REFERENCES usuarios(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
	);

CREATE TABLE monitores (
	id INT PRIMARY KEY AUTO_INCREMENT,
	trabajadorId INT UNIQUE NOT NULL,
	especialidadDeportiva VARCHAR(255) NOT NULL,
	FOREIGN KEY (trabajadorId) REFERENCES trabajadores(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
	);

CREATE TABLE personalMantenimiento (
	id INT PRIMARY KEY AUTO_INCREMENT,
	trabajadorId INT UNIQUE NOT NULL,
	zonaAsignada VARCHAR(255) NOT NULL,
	FOREIGN KEY (trabajadorId) REFERENCES trabajadores(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
	);

CREATE TABLE maquinas (
	id INT PRIMARY KEY AUTO_INCREMENT,
	codigoMaquina INT UNIQUE NOT NULL,
	nombre VARCHAR(255) NOT NULL,
	marca VARCHAR(255) NOT NULL,
	ubicacion VARCHAR(255) NOT NULL
	);

CREATE TABLE averias (
	id INT PRIMARY KEY AUTO_INCREMENT,
	personalMantenimientoId INT NOT NULL,
	maquinaId INT NOT NULL,
	estado ENUM('OPERATIVA', 'AVERIADA', 'EN MANTENIMIENTO') NOT NULL,
	fechaReporte DATE NOT NULL,
	descripcionFallo TEXT NOT NULL,
	estaResuelta BOOL NOT NULL,
	fechaReparacion DATE,
	FOREIGN KEY (personalMantenimientoId) REFERENCES personalMantenimiento(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	FOREIGN KEY (maquinaId) REFERENCES maquinas(id)
		ON DELETE RESTRICT 
		ON UPDATE CASCADE,
	CHECK (fechaReparacion IS NULL OR fechaReparacion >= fechaReporte)
	);

CREATE TABLE clasesColectivas (
	id INT PRIMARY KEY AUTO_INCREMENT,
	monitorId INT NOT NULL,
	disciplina VARCHAR(255) NOT NULL,
	fecha DATE NOT NULL, 
	horaInicio TIME NOT NULL,
	horaFin TIME NOT NULL,
	salaAsignada VARCHAR(10) NOT NULL,
	aforoMaximo INT NOT NULL CHECK(aforoMaximo > 0),
	FOREIGN KEY (monitorId) REFERENCES monitores(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	CHECK(horaInicio < horaFin)
	);

CREATE TABLE reservas (
	id INT PRIMARY KEY AUTO_INCREMENT,
	clienteId INT NOT NULL, 
	claseColectivaId INT NOT NULL,
	fechaReservada DATE NOT NULL,
	estadoReserva ENUM('CONFIRMADA', 'CANCELADA') NOT NULL DEFAULT 'CONFIRMADA',
	UNIQUE (clienteId, claseColectivaId),
	FOREIGN KEY (clienteId) REFERENCES clientes(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	FOREIGN KEY (claseColectivaId) REFERENCES clasesColectivas(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
	);

CREATE TABLE accesos (
	id INT PRIMARY KEY AUTO_INCREMENT,
	clienteId INT NOT NULL,
	fecha DATE NOT NULL,
	horaExacta TIME NOT NULL,
	tornoEntrada INT NOT NULL,
	resultadoAcceso ENUM('PERMITIDO', 'DENEGADO') NOT NULL,
	FOREIGN KEY (clienteId) REFERENCES clientes(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
	);

CREATE TABLE recibos (
	id INT PRIMARY KEY AUTO_INCREMENT,
	clienteId INT NOT NULL,
	tarifaId INT NOT NULL,
	numeroRecibo VARCHAR(255) UNIQUE NOT NULL,
	fechaEmision DATE NOT NULL,
	fechaPago DATE,
	importe DOUBLE(10,2) NOT NULL CHECK(importe >= 0),
	metodoPago ENUM('TARJETA', 'EFECTIVO', 'DOMICILIACIÓN') NOT NULL,
	estadoPago ENUM('PENDIENTE', 'ACEPTADO', 'DEVUELTO') NOT NULL,
	FOREIGN KEY (clienteId) REFERENCES clientes(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	FOREIGN KEY (tarifaId) REFERENCES tarifas(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	CHECK(fechaPago IS NULL OR fechaPago >= fechaEmision)
	);
