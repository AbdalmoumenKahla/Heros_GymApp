const express = require('express');
const app = express();

app.use(express.json());

app.use('/auth', require('./routes/auth'));
app.use('/users', require('./routes/users'));
app.use('/programs', require('./routes/programs'));
app.use('/subscriptions', require('./routes/subscriptions'));

module.exports = app;