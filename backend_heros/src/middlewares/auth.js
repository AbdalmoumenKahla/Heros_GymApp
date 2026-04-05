const jwt = require('jsonwebtoken');
const adminToken = process.env.ADMIN_TOKEN || '';

module.exports = (req, res, next) => {
  const header = req.headers.authorization;

  if (!header) return res.status(401).json({ error: 'No token' });

  const token = header.split(' ')[1];

  if (adminToken && token === adminToken) {
    req.user = { id: 0, role: 'manager', email: 'admin@admin.com' };
    return next();
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded; // { id, role }
    next();
  } catch {
    res.status(403).json({ error: 'Invalid token' });
  }
};