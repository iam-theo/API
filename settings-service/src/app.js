const express = require('express');
const app = express();
app.use(express.json());
const PORT = process.env.PORT || 5000;
app.get('/health', (req, res) => res.json({ status: 'UP' }));
app.listen(PORT, () => console.log('settings-service running on port ' + PORT));
