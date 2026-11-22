const fastify = require('fastify');
const healthRoutes = require('./routes/health');

function buildApp() {
  const app = fastify();

  app.get('/', async () => ({ message: 'OK' }));
  app.register(healthRoutes);

  return app;
}

module.exports = buildApp;
