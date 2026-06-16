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
