const express = require('express');
const healthRouter = require('./routes/health');

const app = express();

app.get('/', (req, res) => {
  res.json({ message: 'OK' });
});

app.use(healthRouter);

module.exports = app;
