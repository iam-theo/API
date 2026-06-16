require('dotenv').config();
const express = require('express');
const app = express();
app.use(express.json());
app.post('/api/kyc/verify', (req, res) => res.json({ status: "KYC Verified" }));
app.listen(5003, () => console.log('KYC Service on 5003'));
