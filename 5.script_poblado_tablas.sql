  INSERT INTO usuarios (dni, nombre, apellidos, telefono, email, fechaNacimiento, direccion) VALUES
	('77874195S', 'Pedro Luis', 'Expósito Fernández', 640158106, 'pedroluis@gmail.com', '2001-11-29', 'Calle Virgen de Guaditoca 3, piso 9'),
	('65478962F', 'Antonio', 'Recio Escobar', 722125985, 'antoniorecio@outlook.es', '2004-12-20', 'Calle Tesalónica 3, 5ºA'),
	('46115329F', 'Mateo', 'Posada Herrero', 659852615, 'maposhe@gmail.com', '2007-10-10', 'Calle Siracusa 2, 3ºA'),
	('40283437H', 'Maria del Pilar', 'Posada Herrero', 655269535, 'marposhe@gmail.com', '2005-07-05', 'Calle Siracusa 2, 3ºA'),
	('27641750M', 'Adrián', 'Páez Sousa', 623511203, 'adripasou@yahoo.es', '2012-12-15', 'Calle Jericó 2, 4ºD'),
	('31743024B', 'Lucía', 'Méndez Navarro', 611482930, 'luciamendez@gmail.com', '1998-03-14', 'Avenida de la Constitución 18, 2ºB'),
	('13565239T', 'Carlos', 'Gómez Salgado', 688741029, 'carlosgomez@outlook.es', '1992-09-22', 'Calle Feria 45, 1º Izq'),
	('26447345J', 'Elena', 'Ríos Caballero', 744509182, 'elenarios@gmail.com', '2000-06-08', 'Calle San Jacinto 12, 3ºC');

INSERT INTO tarifas (nombreTarifa, precio, periodicidad, incluyeClasesColectivas) VALUES
	('Básica', 40.00, 'Mensual', FALSE),
	('Premium', 50.00, 'Mensual', TRUE),
	('Supreme', 135.00, 'Trimestral', FALSE),
	('V.I.P', 140.00, 'Trimestral', TRUE),
	('Anual Básica', 450.00, 'Anual', FALSE),
	('ProUltra4KHD', 500.00, 'Anual', TRUE);

INSERT INTO clientes (usuarioId, tarifaId, estado, codigoLlavero, iban) VALUES
	(1, 2, 'ALTA', '001252330', 'ES9121000418450200051332'),
	(3, 3, 'ALTA', '000003', 'ES1000492352082414205416'),
	(4, 5, 'ALTA', '000004', 'ES3801825678900201234567'),
	(5, 1, 'BAJA', '000005', 'ES7921000813610123456789');

INSERT INTO administradores (usuarioId) VALUES
	(6);

INSERT INTO trabajadores (usuarioId, nuss, salarioBase, turnoTrabajo, iban) VALUES
	(2, '4110244563125', 1950.00, 'MAÑANA', 'ES0400497415215630006458'),
	(7, '2812345678901', 1650.00, 'TARDE', 'ES8021000001123456789012');

INSERT INTO monitores (trabajadorId, especialidadDeportiva) VALUES
	(2, 'Fit Boxing');

INSERT INTO personalMantenimiento (trabajadorId, zonaAsignada) VALUES
	(1, 'Musculación');

INSERT INTO maquinas (codigoMaquina, nombre, marca, ubicacion) VALUES
	(25, 'Jalón al Pecho', 'Technogym', 'Musculación'),
	(26, 'Prensa de Piernas', 'Matrix', 'Musculación'),
	(27, 'Cinta de Correr Pro', 'Life Fitness', 'Cardio');

INSERT INTO averias (personalMantenimientoId, maquinaId, estado, fechaReporte, descripcionFallo, estaResuelta, fechaReparacion) VALUES
	(1, 1, 'AVERIADA', '2026-11-15', 'El cable de la máquina se ha partido', FALSE, NULL),
	(1, 3, 'OPERATIVA', '2026-10-10', 'Fallo en el sensor de velocidad de la cinta', TRUE, '2026-10-12');

INSERT INTO clasesColectivas (monitorId, disciplina, fecha, horaInicio, horaFin, salaAsignada, aforoMaximo) VALUES
	(1, 'Fit Boxing', '2026-11-30', '11:00:00', '12:00:00', 'Sala 1', 30),
	(1, 'Body Pump', '2026-12-01', '18:00:00', '19:00:00', 'Sala 2', 25);

INSERT INTO reservas (clienteId, claseColectivaId, fechaReservada, estadoReserva) VALUES
	(1, 1, '2026-11-30', 'CONFIRMADA'),
	(2, 1, '2026-11-30', 'CONFIRMADA'),
	(3, 2, '2026-12-01', 'CANCELADA');

INSERT INTO accesos (clienteId, fecha, horaExacta, tornoEntrada, resultadoAcceso) VALUES
	(1, '2026-10-29', '16:34:00', 2, 'PERMITIDO'),
	(2, '2026-10-30', '09:15:20', 2, 'PERMITIDO');

INSERT INTO recibos (clienteId, tarifaId, numeroRecibo, fechaEmision, fechaPago, importe, metodoPago, estadoPago) VALUES
	(1, 2, '00000001', '2026-10-20', '2026-10-20', 50.00, 'TARJETA', 'ACEPTADO'),
	(2, 3, '00000002', '2026-11-01', NULL, 135.00, 'EFECTIVO', 'PENDIENTE');
