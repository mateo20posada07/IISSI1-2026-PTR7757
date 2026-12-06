-- RF01 Listado de socios con su estado 

SELECT u.dni, u.nombre, u.apellidos, u.telefono, u.email, c.estado
FROM clientes c
JOIN usuarios u ON u.id = c.usuarioId
ORDER BY c.estado, u.apellidos, u.nombre;

-- RF02 Historial de accesos, del más reciente al más antiguo

SELECT u.nombre, u.apellidos, a.fecha, a.horaExacta, a.tornoEntrada, a.resultadoAcceso
FROM accesos a
JOIN clientes c ON c.id = a.clienteId
JOIN usuarios u ON u.id = c.usuarioId
ORDER BY a.fecha DESC, a.horaExacta DESC;

-- RF03 Recibos devueltos (impagados) con los datos del socio

SELECT r.numeroRecibo, r.fechaEmision, r.importe, r.metodoPago,
       u.nombre, u.apellidos
FROM recibos r
JOIN clientes c ON c.id = r.clienteId
JOIN usuarios u ON u.id = c.usuarioId
WHERE r.estadoPago = 'DEVUELTO'
ORDER BY r.fechaEmision DESC;

-- RF04 Pagos de cada socio: tarifa contratada y recibos

SELECT u.nombre, u.apellidos, t.nombreTarifa, t.precio,
       r.numeroRecibo, r.fechaEmision, r.importe, r.estadoPago
FROM clientes c
JOIN usuarios u ON u.id = c.usuarioId
JOIN tarifas t ON t.id = c.tarifaId
LEFT JOIN recibos r ON r.clienteId = c.id
ORDER BY u.apellidos, r.fechaEmision DESC;

-- RF05 Clases con plazas libres 

SELECT cl.id AS claseId, cl.disciplina, cl.fecha, cl.horaInicio, cl.horaFin,
       cl.salaAsignada, cl.aforoMaximo,
       cl.aforoMaximo - COUNT(r.id) AS plazasLibres
FROM clasesColectivas cl
LEFT JOIN reservas r ON r.claseColectivaId = cl.id AND r.estadoReserva = 'CONFIRMADA'
GROUP BY cl.id, cl.disciplina, cl.fecha, cl.horaInicio, cl.horaFin,
         cl.salaAsignada, cl.aforoMaximo
ORDER BY cl.fecha, cl.horaInicio;

-- RF06 Reservas de los socios ordenadas por fecha de la clase

SELECT u.nombre, u.apellidos, r.estadoReserva, r.fechaReservada,
       cl.disciplina, cl.fecha, cl.horaInicio, cl.salaAsignada
FROM reservas r
JOIN clientes c ON c.id = r.clienteId
JOIN usuarios u ON u.id = c.usuarioId
JOIN clasesColectivas cl ON cl.id = r.claseColectivaId
ORDER BY cl.fecha, cl.horaInicio;

-- RF07 Asistentes confirmados de cada clase frente al aforo

SELECT cl.id AS claseId, cl.disciplina, cl.fecha,
       COUNT(r.id) AS asistentes, cl.aforoMaximo
FROM clasesColectivas cl
LEFT JOIN reservas r ON r.claseColectivaId = cl.id AND r.estadoReserva = 'CONFIRMADA'
GROUP BY cl.id, cl.disciplina, cl.fecha, cl.aforoMaximo
ORDER BY cl.fecha;

-- RF08 Horario de clases de cada monitor

SELECT u.nombre, u.apellidos, cl.disciplina, cl.fecha,
       cl.horaInicio, cl.horaFin, cl.salaAsignada
FROM clasesColectivas cl
JOIN monitores m ON m.id = cl.monitorId
JOIN trabajadores t ON t.id = m.trabajadorId
JOIN usuarios u ON u.id = t.usuarioId
ORDER BY u.apellidos, cl.fecha, cl.horaInicio;

-- RF09 Averías pendientes, de la más antigua a la más reciente

SELECT m.codigoMaquina, m.nombre, m.ubicacion, a.fechaReporte, a.descripcionFallo
FROM averias a
JOIN maquinas m ON m.id = a.maquinaId
WHERE a.estaResuelta = FALSE
ORDER BY a.fechaReporte ASC;


-- RF10 Número de averías de cada máquina 

SELECT m.codigoMaquina, m.nombre, COUNT(a.id) AS totalAverias
FROM maquinas m
LEFT JOIN averias a ON a.maquinaId = m.id
GROUP BY m.codigoMaquina, m.nombre
ORDER BY totalAverias DESC;

-- 11 Ingresos cobrados por tarifa 

SELECT t.nombreTarifa, COUNT(r.id) AS recibos, SUM(r.importe) AS ingresos
FROM recibos r
JOIN tarifas t ON t.id = r.tarifaId
WHERE r.estadoPago = 'ACEPTADO'
GROUP BY t.nombreTarifa
ORDER BY ingresos DESC;

-- 12 Reservas confirmadas por disciplina 

SELECT cl.disciplina, COUNT(r.id) AS reservasConfirmadas
FROM clasesColectivas cl
JOIN reservas r ON r.claseColectivaId = cl.id
WHERE r.estadoReserva = 'CONFIRMADA'
GROUP BY cl.disciplina
ORDER BY reservasConfirmadas DESC;

-- 13 Importe máximo de recibo por tarifa 

SELECT t.nombreTarifa, MAX(r.importe) AS importeMaximo
FROM recibos r
JOIN tarifas t ON t.id = r.tarifaId
GROUP BY t.nombreTarifa
ORDER BY importeMaximo DESC;

-- 14 Salario medio de los trabajadores por turno

SELECT turnoTrabajo, AVG(salarioBase) AS salarioMedio
FROM trabajadores
GROUP BY turnoTrabajo
ORDER BY salarioMedio DESC;
