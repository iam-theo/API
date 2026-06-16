const mongoose = require('mongoose');
const UserSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String },
  role: { type: String, default: 'user' },
  provider: { type: String, default: 'local' },
  providerId: String
});
module.exports = mongoose.model('User', UserSchema);
