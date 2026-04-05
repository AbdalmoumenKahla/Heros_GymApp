const db = require('../db');

exports.createProgram = async (req, res) => {
  const { name, description, trainer_id } = req.body;

  const result = await db.query(
    'INSERT INTO programs (name, description, trainer_id) VALUES ($1,$2,$3) RETURNING *',
    [name, description, trainer_id]
  );

  res.json(result.rows[0]);
};

exports.getPrograms = async (req, res) => {
  const result = await db.query('SELECT * FROM programs');
  res.json(result.rows);
};

exports.deleteProgram = async (req, res) => {
  await db.query('DELETE FROM programs WHERE id=$1', [req.params.id]);
  res.json({ message: 'Deleted' });
};