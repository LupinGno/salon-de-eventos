// Gastos de administración
const conexion = require('../database/db')
const { decimal } = require('./formatos')

const CONCEPTOS = {
    compra_brincolin: 'Compra de brincolín',
    compra_salon: 'Compra de salón',
    reparacion_brincolin: 'Reparación de brincolín'
}

// lee el costo de un formulario; null si no es válido 
const leerCosto = valor => (valor === undefined || String(valor).trim() === '') ? null : decimal(valor, 0, 9999999)

async function registrar(db, { concepto, monto, brincolinId = null, salonId = null, descripcion }, usuarioId) {
    if (!(Number(monto) > 0)) return null
    const [r] = await db.query(
        'INSERT INTO gastos_admin (concepto, monto, brincolin_id, salon_id, descripcion, usuario_id) VALUES (?, ?, ?, ?, ?, ?)',
        [concepto, monto, brincolinId, salonId, String(descripcion).slice(0, 200), usuarioId])
    return r.insertId
}

// gastos entre dos fechas (YYYY-MM-DD), para el consolidado
async function entre(desde, hasta) {
    const [filas] = await conexion.query(
        `SELECT g.*, u.nombre AS usuario FROM gastos_admin g JOIN usuarios u ON u.id = g.usuario_id
          WHERE g.creado_en >= ? AND g.creado_en < DATE_ADD(?, INTERVAL 1 DAY) ORDER BY g.creado_en DESC`, [desde, hasta])
    filas.forEach(g => { g.monto = Number(g.monto); g.concepto_texto = CONCEPTOS[g.concepto] })
    return { filas, total: Math.round(filas.reduce((s, g) => s + g.monto, 0) * 100) / 100 }
}

module.exports = { CONCEPTOS, leerCosto, registrar, entre }
