// Revisa al arrancar que la base de datos exista y responda
const conexion = require('./db')

async function revisar() {
    try {
        const [[{ base, tablas }]] = await conexion.query(
            `SELECT DATABASE() AS base,
                    (SELECT COUNT(*) FROM information_schema.TABLES
                      WHERE TABLE_SCHEMA = DATABASE()) AS tablas`)

        if (!tablas) {
            console.warn(`\n⚠  La base de datos "${base}" existe pero está vacía.`)
            console.warn('   Instálala con base_de_datos/instalar_todo.sql (docker compose down -v y docker compose up -d).\n')
            return ['base vacía']
        }
        return []
    } catch (error) {
        if (error.code === 'ER_BAD_DB_ERROR') {
            console.warn('\n  No existe la base de datos configurada en .env.')
            console.warn('   Créala con base_de_datos/instalar_todo.sql (docker compose up -d).\n')
            return ['no existe la base']
        }
        console.warn('\n  No se pudo conectar a MySQL:', error.code || error.message)
        console.warn('   Revisa que Docker esté encendido (docker compose up -d) y los datos de conexión en .env.\n')
        return ['sin conexión']
    }
}

module.exports = { revisar }