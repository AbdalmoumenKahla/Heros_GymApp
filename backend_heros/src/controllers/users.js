const db = require('../db');

function publicUser(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    created_at: user.created_at,
  };
}

exports.createUser = async (req, res) => {
  const { name, email, password_hash, role } = req.body;

  const result = await db.query(
    'INSERT INTO users (name, email, password_hash, role) VALUES ($1,$2,$3,$4) RETURNING *',
    [name, email, password_hash, role]
  );

  res.status(201).json(publicUser(result.rows[0]));
};

exports.getUsers = async (req, res) => {
  const result = await db.query('SELECT id, name, email, role, created_at FROM users');
  res.json(result.rows);
};

exports.getUserById = async (req, res) => {
  const result = await db.query(
    'SELECT id, name, email, role, created_at FROM users WHERE id = $1',
    [req.params.id]
  );
  res.json(result.rows[0] || null);
};

exports.getSubscribers = async (req, res) => {
  const result = await db.query(
    `SELECT DISTINCT u.id, u.name, u.email
     FROM users u
     JOIN subscriptions s ON u.id = s.subscriber_id
     JOIN programs p ON s.program_id = p.id
     WHERE p.trainer_id = $1
     ORDER BY u.name`,
    [req.params.trainer_id]
  );
  res.json(result.rows);
};


exports.updateUser = async (req, res) => {
  const { name } = req.body;

  const result = await db.query(
    'UPDATE users SET name=$1 WHERE id=$2 RETURNING id, name, email, role, created_at',
    [name, req.params.id]
  );

  res.json(result.rows[0] || null);
};

exports.deleteUser = async (req, res) => {
  await db.query('DELETE FROM users WHERE id=$1', [req.params.id]);
  res.json({ message: 'Deleted' });
};