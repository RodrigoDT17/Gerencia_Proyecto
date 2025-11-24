const { pool } = require('../config/database');

// GET /api/configuracion
const getConfiguracion = async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM configuracion LIMIT 1');

        if (rows.length === 0) {
            // Si no existe, crear una por defecto
            await pool.query(`
        INSERT INTO configuracion (stock_minimo, dias_alerta_caducidad, nombre_empresa)
        VALUES (300, 7, 'Huevify')
      `);
            const [newRows] = await pool.query('SELECT * FROM configuracion LIMIT 1');
            return res.json(newRows[0]);
        }

        res.json(rows[0]);
    } catch (error) {
        console.error('Error en getConfiguracion:', error);
        res.status(500).json({
            error: 'Error del servidor',
            message: 'No se pudo obtener la configuración'
        });
    }
};

// POST /api/configuracion (Actualizar o Crear)
const updateConfiguracion = async (req, res) => {
    try {
        const { stockMinimo, diasAlertaCaducidad, nombreEmpresa, id } = req.body;

        // Mapear camelCase a snake_case
        const stock_minimo = stockMinimo !== undefined ? stockMinimo : req.body.stock_minimo;
        const dias_alerta_caducidad = diasAlertaCaducidad !== undefined ? diasAlertaCaducidad : req.body.dias_alerta_caducidad;
        const nombre_empresa = nombreEmpresa !== undefined ? nombreEmpresa : req.body.nombre_empresa;

        console.log('⚙️ Actualizando configuración:', { stock_minimo, dias_alerta_caducidad, nombre_empresa });

        // Verificar si existe configuración
        const [rows] = await pool.query('SELECT id FROM configuracion LIMIT 1');

        if (rows.length > 0) {
            const configId = id || rows[0].id;

            // Actualizar existente
            await pool.query(`
        UPDATE configuracion 
        SET stock_minimo = COALESCE(?, stock_minimo),
            dias_alerta_caducidad = COALESCE(?, dias_alerta_caducidad),
            nombre_empresa = COALESCE(?, nombre_empresa)
        WHERE id = ?
      `, [stock_minimo, dias_alerta_caducidad, nombre_empresa, configId]);

            const [updated] = await pool.query('SELECT * FROM configuracion WHERE id = ?', [configId]);

            console.log('✅ Configuración actualizada');
            res.json(updated[0]);
        } else {
            // Crear nueva
            const [result] = await pool.query(`
        INSERT INTO configuracion (stock_minimo, dias_alerta_caducidad, nombre_empresa)
        VALUES (?, ?, ?)
      `, [
                stock_minimo || 300,
                dias_alerta_caducidad || 7,
                nombre_empresa || 'Huevify'
            ]);

            const [created] = await pool.query('SELECT * FROM configuracion WHERE id = ?', [result.insertId]);

            console.log('✅ Configuración creada');
            res.json(created[0]);
        }

    } catch (error) {
        console.error('Error en updateConfiguracion:', error);
        res.status(500).json({
            error: 'Error del servidor',
            message: 'No se pudo actualizar la configuración'
        });
    }
};

// PUT /api/configuracion/:id
const updateConfiguracionById = async (req, res) => {
    req.body.id = req.params.id;
    return updateConfiguracion(req, res);
};

module.exports = {
    getConfiguracion,
    updateConfiguracion,
    updateConfiguracionById
};
