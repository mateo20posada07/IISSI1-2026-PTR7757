DROP TRIGGER IF EXISTS RN01_tiempo_minimo_accesos;
DROP TRIGGER IF EXISTS RN02_aforo_reserva;
DROP TRIGGER IF EXISTS RN03_monitor_solapado;
DROP TRIGGER IF EXISTS RN04_estado_cliente_acceso;
DROP TRIGGER IF EXISTS RN05_responsable_monitor;
DROP TRIGGER IF EXISTS RN05_monitor_no_mantenimiento;
DROP TRIGGER IF EXISTS RN05_mantenimiento_no_monitor;
DROP TRIGGER IF EXISTS RN06_sala_clase;
DROP TRIGGER IF EXISTS RN07_iban_domiciliacion;

DELIMITER //

CREATE TRIGGER RN01_tiempo_minimo_accesos
BEFORE INSERT ON accesos
FOR EACH ROW
BEGIN
    DECLARE v_ultimo DATETIME;

    IF NEW.resultadoAcceso = 'PERMITIDO' THEN
        SELECT MAX(TIMESTAMP(fecha, horaExacta)) INTO v_ultimo
        FROM accesos
        WHERE clienteId = NEW.clienteId
          AND resultadoAcceso = 'PERMITIDO';

        IF v_ultimo IS NOT NULL
           AND TIMESTAMPDIFF(SECOND, v_ultimo, TIMESTAMP(NEW.fecha, NEW.horaExacta)) < 4 * 3600 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN01: deben pasar al menos 4 horas desde el ultimo acceso con este NFC';
        END IF;
    END IF;
END//


CREATE TRIGGER RN02_aforo_reserva
BEFORE INSERT ON reservas
FOR EACH ROW
BEGIN
    DECLARE v_aforo INT;
    DECLARE v_confirmadas INT;

    IF NEW.estadoReserva = 'CONFIRMADA' THEN
        SELECT aforoMaximo INTO v_aforo
        FROM clasesColectivas WHERE id = NEW.claseColectivaId;

        SELECT COUNT(*) INTO v_confirmadas
        FROM reservas
        WHERE claseColectivaId = NEW.claseColectivaId
          AND estadoReserva = 'CONFIRMADA';

        IF v_confirmadas >= v_aforo THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN02: la clase ha completado su aforo, no quedan plazas';
        END IF;
    END IF;
END//


CREATE TRIGGER RN03_monitor_solapado
BEFORE INSERT ON clasesColectivas
FOR EACH ROW
BEGIN
    DECLARE v_solapes INT;

    SELECT COUNT(*) INTO v_solapes
    FROM clasesColectivas
    WHERE monitorId = NEW.monitorId
      AND fecha = NEW.fecha
      AND NEW.horaInicio < horaFin
      AND NEW.horaFin > horaInicio;

    IF v_solapes > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN03: el monitor ya tiene una clase que se solapa en ese horario';
    END IF;
END//


CREATE TRIGGER RN04_estado_cliente_acceso
BEFORE INSERT ON accesos
FOR EACH ROW
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_devueltos INT;

    IF NEW.resultadoAcceso = 'PERMITIDO' THEN
        SELECT estado INTO v_estado
        FROM clientes WHERE id = NEW.clienteId;

        SELECT COUNT(*) INTO v_devueltos
        FROM recibos
        WHERE clienteId = NEW.clienteId AND estadoPago = 'DEVUELTO';

        IF v_estado != 'ALTA' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN04: el cliente no esta en estado ALTA, acceso no permitido';
        END IF;

        IF v_devueltos > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN04: el cliente tiene recibos devueltos, acceso no permitido';
        END IF;
    END IF;
END//


CREATE TRIGGER RN05_responsable_monitor
BEFORE INSERT ON clasesColectivas
FOR EACH ROW
BEGIN
    DECLARE v_es_monitor INT;

    SELECT COUNT(*) INTO v_es_monitor
    FROM monitores WHERE id = NEW.monitorId;

    IF v_es_monitor = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN05: solo un trabajador de tipo Monitor puede ser responsable de una clase';
    END IF;
END//


CREATE TRIGGER RN05_monitor_no_mantenimiento
BEFORE INSERT ON monitores
FOR EACH ROW
BEGIN
    DECLARE v_es_mantenimiento INT;

    SELECT COUNT(*) INTO v_es_mantenimiento
    FROM personalMantenimiento WHERE trabajadorId = NEW.trabajadorId;

    IF v_es_mantenimiento > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN05: el trabajador ya es Personal de Mantenimiento, no puede ser Monitor';
    END IF;
END//


CREATE TRIGGER RN05_mantenimiento_no_monitor
BEFORE INSERT ON personalMantenimiento
FOR EACH ROW
BEGIN
    DECLARE v_es_monitor INT;

    SELECT COUNT(*) INTO v_es_monitor
    FROM monitores WHERE trabajadorId = NEW.trabajadorId;

    IF v_es_monitor > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN05: el trabajador ya es Monitor, no puede ser Personal de Mantenimiento';
    END IF;
END//


CREATE TRIGGER RN06_sala_clase
BEFORE INSERT ON clasesColectivas
FOR EACH ROW
BEGIN
    DECLARE v_solapes INT;

    SELECT COUNT(*) INTO v_solapes
    FROM clasesColectivas
    WHERE salaAsignada = NEW.salaAsignada
      AND fecha = NEW.fecha
      AND NEW.horaInicio < horaFin
      AND NEW.horaFin > horaInicio;

    IF v_solapes > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN06: la sala ya tiene una clase que se solapa en ese horario';
    END IF;
END//


CREATE TRIGGER RN07_iban_domiciliacion
BEFORE INSERT ON recibos
FOR EACH ROW
BEGIN
    DECLARE v_iban VARCHAR(255);

    IF NEW.metodoPago = 'DOMICILIACIÓN' THEN
        SELECT iban INTO v_iban
        FROM clientes WHERE id = NEW.clienteId;

        IF v_iban IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'RN07: el cliente necesita un IBAN para pagar por domiciliacion';
        END IF;
    END IF;
END//

DELIMITER ;
