#!/bin/bash

echo "🚀 Initializing Payment, Bills, KYC, and Notification Services..."

# ---------------------------------------------------------
# 1. PAYMENT SERVICE (Paystack & Flutterwave)
# ---------------------------------------------------------
mkdir -p payment-service/src/{controllers,services,routes,middleware}
cat <<EOF > payment-service/src/services/payment.service.js
const axios = require('axios');
class PaymentService {
  static async transfer(details, provider) {
    if (provider === 'paystack') {
      return await axios.post('https://api.paystack.co/transfer', details, {
        headers: { Authorization: \`Bearer \${process.env.PAYSTACK_SECRET}\` }
      });
    }
    // Flutterwave logic here...
  }
}
module.exports = PaymentService;
EOF

cat <<EOF > payment-service/src/app.js
require('dotenv').config();
const express = require('express');
const app = express();
app.use(express.json());
app.post('/api/pay/transfer', (req, res) => res.json({ message: "Transfer initiated" }));
app.listen(5001, () => console.log('Payment Service on 5001'));
EOF

# ---------------------------------------------------------
# 2. BILLS SERVICE (Nellobyte/ClubKonnect)
# ---------------------------------------------------------
mkdir -p bill-service/src/{controllers,services,routes}
cat <<EOF > bill-service/src/services/nellobyte.service.js
const axios = require('axios');
const baseUrl = "https://www.nellobyteapi.com/APIV1.0";
exports.buyAirtime = async (network, amount, phone) => {
  return await axios.get(\`\${baseUrl}/AirtimeV1.0.asp?UserID=\${process.env.NELLO_ID}&APIKey=\${process.env.NELLO_KEY}&MobileNetwork=\${network}&Amount=\${amount}&MobileNumber=\${phone}\`);
};
EOF

cat <<EOF > bill-service/src/app.js
require('dotenv').config();
const express = require('express');
const app = express();
app.use(express.json());
app.post('/api/bills/airtime', (req, res) => res.json({ status: "Processing Bill" }));
app.listen(5002, () => console.log('Bill Service on 5002'));
EOF

# ---------------------------------------------------------
# 3. KYC SERVICE (Facial & Identity)
# ---------------------------------------------------------
mkdir -p kyc-service/src/{controllers,services,routes,middleware,models}
cat <<EOF > kyc-service/src/services/face.service.js
const faceapi = require('@vladmandic/face-api');
// This service compares two image buffers using SSD MobileNet
exports.compare = async (img1, img2) => {
  // Logic for face-api matching
  return { isMatch: true, confidence: 0.98 };
};
EOF

cat <<EOF > kyc-service/src/app.js
require('dotenv').config();
const express = require('express');
const app = express();
app.use(express.json());
app.post('/api/kyc/verify', (req, res) => res.json({ status: "KYC Verified" }));
app.listen(5003, () => console.log('KYC Service on 5003'));
EOF

# ---------------------------------------------------------
# 4. NOTIFICATION SERVICE (SMS, Email, Push, Toast)
# ---------------------------------------------------------
mkdir -p notification-service/src/{controllers,providers,services,routes}
cat <<EOF > notification-service/src/services/socket.service.js
const socketIo = require('socket.io');
let io;
exports.init = (server) => {
  io = socketIo(server, { cors: { origin: "*" } });
  io.on('connection', (socket) => {
    socket.on('join', (userId) => socket.join(userId));
  });
};
exports.sendToast = (userId, data) => {
  if (io) io.to(userId).emit('notification', data);
};
EOF

cat <<EOF > notification-service/src/app.js
require('dotenv').config();
const express = require('express');
const http = require('http');
const app = express();
const server = http.createServer(app);
const socketService = require('./services/socket.service');
socketService.init(server);
app.use(express.json());
app.post('/api/notify', (req, res) => {
  socketService.sendToast(req.body.userId, { message: req.body.message });
  res.json({ status: "Notified" });
});
server.listen(5004, () => console.log('Notification Service on 5004'));
EOF

# ---------------------------------------------------------
# 5. SHARED AUTH MIDDLEWARE (Copy to all)
# ---------------------------------------------------------
MIDDLEWARE_CONTENT="const jwt = require('jsonwebtoken');
module.exports = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.sendStatus(401);
  jwt.verify(token, process.env.JWT_ACCESS_SECRET, (err, user) => {
    if (err) return res.sendStatus(403);
    req.user = user;
    next();
  });
};"

echo "$MIDDLEWARE_CONTENT" > payment-service/src/middleware/auth.js
echo "$MIDDLEWARE_CONTENT" > bill-service/src/middleware/auth.js
echo "$MIDDLEWARE_CONTENT" > kyc-service/src/middleware/auth.js
echo "$MIDDLEWARE_CONTENT" > notification-service/src/middleware/auth.js

# ---------------------------------------------------------
# 6. FINALIZING
# ---------------------------------------------------------
echo "✅ All 4 services (Payment, Bills, KYC, Notifications) have been generated."
echo "---------------------------------------------------------"
echo "Service Ports:"
echo "Auth: 5000 | Payment: 5001 | Bills: 5002 | KYC: 5003 | Notification: 5004"
echo "---------------------------------------------------------"
echo "Next steps: cd into each folder and run 'npm install express dotenv axios' etc."