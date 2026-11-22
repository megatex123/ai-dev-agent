require('dotenv').config();
const buildApp = require('./app');

const port = process.env.PORT || 3003;
const app = buildApp();

app.listen({ port, host: '0.0.0.0' }, (err) => {
  if (err) {
    console.error(err);
    process.exit(1);
  }
});
