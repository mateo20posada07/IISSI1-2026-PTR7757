DELIMITER //
CREATE OR REPLACE FUNCTION aforoRestante (clase_colectiva_id INT)
RETURNS INT
READS SQL DATA
BEGIN 
	DECLARE aforo_libre INT;
	SELECT (aforoMaximo - COUNT(reservas.id)) INTO aforo_libre
		FROM clasescolectivas
		LEFT JOIN reservas ON reservas.claseColectivaId = clasescolectivas.id
			AND reservas.estadoReserva = 'CONFIRMADA'
		WHERE clasescolectivas.id = clase_colectiva_id
		GROUP BY clasescolectivas.id, clasescolectivas.aforoMaximo;
	RETURN aforo_libre;

END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE FUNCTION ultimoAccesoCliente (cliente_id INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE duracion INT;
	
	SELECT TIMESTAMPDIFF(HOUR, TIMESTAMP(fecha, horaExacta), NOW()) INTO duracion
		FROM accesos
		WHERE clienteId = cliente_id
			AND resultadoAcceso = 'PERMITIDO'
		ORDER BY fecha DESC, horaExacta DESC
		LIMIT 1;
	
	IF duracion IS NULL THEN
		SET duracion = 1000;
	END IF;
	
	RETURN duracion;

END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE FUNCTION totalDeudaCliente (cliente_id INT)
RETURNS DOUBLE (10, 2)
READS SQL DATA
BEGIN
	DECLARE deuda DOUBLE (10, 2);
	SELECT SUM(importe) INTO deuda
		FROM recibos
		WHERE clienteId = cliente_id
			AND estadoPago IN ('PENDIENTE', 'DEVUELTO');
	
	IF deuda IS NULL THEN
		SET deuda = 0;
	END IF;
		
	RETURN deuda;
	
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE FUNCTION totalReservasCliente (cliente_id INT)
RETURNS INT 
READS SQL DATA
BEGIN
	DECLARE contador INT;
	SELECT COUNT(*) INTO contador
		FROM reservas
		WHERE reservas.clienteId = cliente_id
			AND estadoReserva IN ('CONFIRMADA');
	RETURN contador;		

END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE FUNCTION averiasSinResolverDeUnaMaquina (maquina_id INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE contador INT;
	SELECT COUNT(*) INTO contador
		FROM averias
		WHERE averias.maquinaId = maquina_id
			AND estaResuelta = FALSE;
	RETURN contador;

END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE FUNCTION clasesPorMonitor (monitor_id INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE contador INT;
	SELECT COUNT(*) INTO contador
		FROM clasescolectivas
		WHERE clasescolectivas.monitorId = monitor_id;
	RETURN contador;

END //
DELIMITER ;





DELIMITER //
CREATE OR REPLACE PROCEDURE crearReserva (
	IN cliente_id INT,
	IN clasecolectiva_id INT)
BEGIN
	IF aforoRestante(clasecolectiva_id) > 0 THEN
		INSERT INTO reservas (clienteId, claseColectivaId, fechaReservada, estadoReserva) VALUES
			(cliente_id, clasecolectiva_id, CURDATE(), 'CONFIRMADA'); 
	ELSE 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No quedan plazas libres en esta clase';
	END IF;
		
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE PROCEDURE anularReserva (
	IN reserva_id INT)
BEGIN 
	UPDATE reservas
		SET estadoReserva = 'CANCELADA'
		WHERE id = reserva_id;
	
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE PROCEDURE pagarRecibo (
	IN recibo_id INT)
BEGIN 
	DECLARE cliente INT;
	
	DECLARE EXIT HANDLER FOR SQLEXCEPTION 
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	
	START TRANSACTION;
		UPDATE recibos
			SET estadoPago = 'ACEPTADO', fechaPago = CURDATE()
			WHERE id = recibo_id;
		
		SELECT clienteId INTO cliente
			FROM recibos
			WHERE id = recibo_id;
		
		IF totalDeudaCliente(cliente) = 0 THEN
			UPDATE clientes
				SET estado = 'ALTA'
				WHERE id = cliente AND estado = 'SUSPENDIDO';
		END IF;
	COMMIT;

END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE PROCEDURE registrarAveria (
	IN personal_mantenimiento INT,
	IN maquina_id INT,
	IN descripcion VARCHAR(255))
BEGIN
	INSERT INTO averias (personalMantenimientoId, maquinaId, estado, fechaReporte, descripcionFallo, estaResuelta, fechaReparacion) VALUES
		(personal_mantenimiento, maquina_id, 'AVERIADA', CURDATE(), descripcion, FALSE, NULL);

END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE PROCEDURE resolverAveria (
	IN averia_id INT)
BEGIN
	DECLARE resuelta BOOL;
	
	SELECT estaResuelta INTO resuelta
		FROM averias
		WHERE id = averia_id;
	
	IF resuelta = FALSE THEN
		UPDATE averias
			SET estado = 'OPERATIVA', estaResuelta = TRUE, fechaReparacion = CURDATE()
			WHERE id = averia_id;
	ELSE 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La avería ya estaba resuelta';
	END IF;
		
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE PROCEDURE verificarAccesoCliente (
	IN cliente_id INT,
	IN num_torno INT)
BEGIN
	DECLARE estadoCliente VARCHAR(25);
	DECLARE acceso VARCHAR(25);
	
	SELECT estado INTO estadoCliente
		FROM clientes
		WHERE id = cliente_id;
	
	IF estadoCliente = 'ALTA' AND totalDeudaCliente(cliente_id) = 0 AND ultimoAccesoCliente(cliente_id) >= 4 THEN
		SET acceso = 'PERMITIDO';
	ELSE 
		SET acceso = 'DENEGADO';
	END IF;
	
	INSERT INTO accesos (clienteId, fecha, horaExacta, tornoEntrada, resultadoAcceso) VALUES
		(cliente_id, CURDATE(), CURTIME(), num_torno, acceso);

END //
DELIMITER ;
