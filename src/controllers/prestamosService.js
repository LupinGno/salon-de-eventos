// Préstamos a empleados
const conexion = require('../database/db')
const { ErrorNegocio } = require('./menuService')
const formatos = require('./formatos')

const redondear = n => Math.round(n * 100) / 100

// lo que debe un empleado 
async function saldoDe(db, empleadoId) {
    const [[s]] = await db.query(
        `SELECT COALESCE((SELECT -SUM(monto) FROM movimientos_caja WHERE responsable_id = ? AND clase = 'prestamo' AND estado = 'aprobado'), 0)
              - COALESCE((SELECT SUM(monto) FROM movimientos_caja WHERE responsable_id = ? AND clase = 'abono' AND estado = 'aprobado'), 0)
              - COALESCE((SELECT SUM(monto) FROM descuentos_nomina WHERE empleado_id = ?), 0) AS debe`,
        [empleadoId, empleadoId, empleadoId])
    return redondear(Number(s.debe))
}

// una fila por empleado que alguna vez pidió prestado
async function saldos() {
    const [filas] = await conexion.query(`
        SELECT u.id, u.nombre, r.nombre AS rol, u.activo,
               COALESCE(p.prestado, 0) AS prestado, COALESCE(a.abonado, 0) AS abonado, COALESCE(d.descontado, 0) AS descontado,
               p.ultimo
          FROM usuarios u JOIN roles r ON r.id = u.rol_id
          JOIN (SELECT responsable_id, -SUM(monto) AS prestado, MAX(COALESCE(autorizado_en, creado_en)) AS ultimo FROM movimientos_caja
                 WHERE clase = 'prestamo' AND estado = 'aprobado' GROUP BY responsable_id) p ON p.responsable_id = u.id
          LEFT JOIN (SELECT responsable_id, SUM(monto) AS abonado FROM movimientos_caja
                      WHERE clase = 'abono' AND estado = 'aprobado' GROUP BY responsable_id) a ON a.responsable_id = u.id
          LEFT JOIN (SELECT empleado_id, SUM(monto) AS descontado FROM descuentos_nomina GROUP BY empleado_id) d ON d.empleado_id = u.id
         ORDER BY u.nombre`)
    filas.forEach(f => {
        ['prestado', 'abonado', 'descontado'].forEach(k => { f[k] = Number(f[k]) })
        f.debe = redondear(f.prestado - f.abonado - f.descontado)
    })
    const total = redondear(filas.reduce((s, f) => s + f.debe, 0))
    return { filas, total }
}

// historial de préstamos, abonos y descuentos
async function historial(empleadoId = null, limite = 100) {
    const filtroMov = empleadoId ? 'AND m.responsable_id = ?' : ''
    const filtroDesc = empleadoId ? 'AND d.empleado_id = ?' : ''
    const params = empleadoId ? [empleadoId, empleadoId] : []
    const [filas] = await conexion.query(`
        SELECT * FROM (
            SELECT m.clase AS tipo, ABS(m.monto) AS monto, m.concepto AS nota, COALESCE(m.autorizado_en, m.creado_en) AS fecha,
                   e.nombre AS empleado, u.nombre AS registro, c.nombre AS donde
              FROM movimientos_caja m JOIN usuarios e ON e.id = m.responsable_id JOIN usuarios u ON u.id = m.usuario_id
              JOIN cajas c ON c.id = m.caja_id
             WHERE m.clase IN ('prestamo', 'abono') AND m.estado = 'aprobado' ${filtroMov}
            UNION ALL
            SELECT 'nomina', d.monto, d.nota, d.creado_en, e.nombre, u.nombre, 'Nómina'
              FROM descuentos_nomina d JOIN usuarios e ON e.id = d.empleado_id JOIN usuarios u ON u.id = d.usuario_id
             WHERE 1 = 1 ${filtroDesc}
        ) x ORDER BY x.fecha DESC LIMIT ${Number(limite)}`, params)
    filas.forEach(f => { f.monto = Number(f.monto) })
    return filas
}

// el administrador descuenta de la nómina parte de lo que debe un empleado
async function descontarNomina(datos, usuario) {
    datos = datos || {}
    const empleadoId = formatos.entero(datos.empleado_id, 1)
    const monto = formatos.decimal(datos.monto, 0.01, 100000)
    const nota = formatos.texto(datos.nota)
    if (!empleadoId) throw new ErrorNegocio('Elige al empleado.', 422)
    if (monto === null) throw new ErrorNegocio('Escribe un monto mayor a $0.', 422)
    if (nota.length < 5 || nota.length > 150) throw new ErrorNegocio('Escribe de qué quincena o por qué (5 a 150 letras).', 422)
    const db = await conexion.getConnection()
    try {
        await db.beginTransaction()
        const [[e]] = await db.query('SELECT id, nombre FROM usuarios WHERE id = ? FOR UPDATE', [empleadoId])
        if (!e) throw new ErrorNegocio('Ese empleado no existe.', 404)
        const debe = await saldoDe(db, e.id)
        if (debe <= 0) throw new ErrorNegocio(`${e.nombre} no debe nada.`, 409)
        if (monto > debe) throw new ErrorNegocio(`${e.nombre} solo debe ${formatos.dinero(debe)}.`, 409)
        const [r] = await db.query('INSERT INTO descuentos_nomina (empleado_id, monto, nota, usuario_id) VALUES (?, ?, ?, ?)',
            [e.id, monto, nota, usuario.id])
        await db.commit()
        return { id: r.insertId, empleado_id: e.id, monto, debe: redondear(debe - monto) }
    } catch (err) { await db.rollback(); throw err } finally { db.release() }
}

module.exports = { saldoDe, saldos, historial, descontarNomina }
