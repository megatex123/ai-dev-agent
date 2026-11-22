async function healthRoutes(fastify) {
  fastify.get('/health', async () => ({ status: 'healthy' }));
}

module.exports = healthRoutes;
