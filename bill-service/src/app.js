require('dotenv').config();
const express = require('express');
const app = express();
app.use(express.json());
app.post('/api/bills/airtime', (req, res) => res.json({ status: "Processing Bill" }));
app.listen(5002, () => console.log('Bill Service on 5002'));
