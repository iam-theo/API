require('dotenv').config();
const express = require('express');
const app = express();
app.use(express.json());
app.post('/api/pay/transfer', (req, res) => res.json({ message: "Transfer initiated" }));
app.listen(5001, () => console.log('Payment Service on 5001'));
