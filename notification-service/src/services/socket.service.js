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
