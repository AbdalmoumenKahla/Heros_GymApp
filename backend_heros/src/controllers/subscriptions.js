const db = require('../db');

exports.subscribe = async (req, res) => {
  const { subscriber_id, program_id, start_date, end_date } = req.body;

  const result = await db.query(
    `INSERT INTO subscriptions 
     (subscriber_id, program_id, start_date, end_date)
     VALUES ($1,$2,$3,$4)
     RETURNING *`,
    [subscriber_id, program_id, start_date, end_date]
  );

  res.json(result.rows[0]);
};

exports.getSubscriptions = async (req, res) => {
  const result = await db.query('SELECT * FROM subscriptions');
  res.json(result.rows);
};

exports.deleteSubscription = async (req, res) => {
  await db.query(
    'DELETE FROM subscriptions WHERE id=$1',
    [req.params.id]
  );
  res.json({ message: 'Deleted' });
};