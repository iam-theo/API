#!/bin/bash

# Define the project root
ROOT="auth-service"

echo "🚀 Starting Auth Service installation..."

# 1. Create Directory Structure
mkdir -p $ROOT/src/{config,controllers,middleware,models,routes,services}

# 2. Create package.json
cat <<EOF > $ROOT/package.json
{
  "name": "auth-service",
  "version": "1.0.0",
  "description": "Scalable Auth Microservice with RBAC and OAuth",
  "main": "src/app.js",
  "scripts": {
    "start": "node src/app.js",
    "dev": "nodemon src/app.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "jsonwebtoken": "^9.0.0",
    "bcryptjs": "^2.4.3",
    "passport": "^0.6.0",
    "passport-google-oauth20": "^2.0.0",
    "passport-github2": "^0.1.12",
    "passport-facebook": "^3.0.0",
    "mongoose": "^7.0.0",
    "dotenv": "^16.0.3",
    "cookie-parser": "^1.4.6",
    "cors": "^2.8.5"
  }
}
EOF

# 3. Create .env Template
cat <<EOF > $ROOT/.env
PORT=5000
MONGO_URI=mongodb://localhost:27017/auth_db
JWT_ACCESS_SECRET=super_secret_access_key
JWT_REFRESH_SECRET=super_secret_refresh_key
GOOGLE_CLIENT_ID=your_google_id
GOOGLE_CLIENT_SECRET=your_google_secret
GITHUB_CLIENT_ID=your_github_id
GITHUB_CLIENT_SECRET=your_github_secret
FACEBOOK_APP_ID=your_fb_id
FACEBOOK_APP_SECRET=your_fb_secret
EOF

# 4. Create Models (User & Role)
cat <<EOF > $ROOT/src/models/Role.js
const mongoose = require('mongoose');
const RoleSchema = new mongoose.Schema({
  name: { type: String, required: true, unique: true },
  permissions: [String]
});
module.exports = mongoose.model('Role', RoleSchema);
EOF

cat <<EOF > $ROOT/src/models/User.js
const mongoose = require('mongoose');
const UserSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String },
  role: { type: String, default: 'user' },
  provider: { type: String, default: 'local' },
  providerId: String
});
module.exports = mongoose.model('User', UserSchema);
EOF

# 5. Create Token Service
cat <<EOF > $ROOT/src/services/token.service.js
const jwt = require('jsonwebtoken');

exports.generateTokens = (user) => {
  const accessToken = jwt.sign(
    { id: user._id, email: user.email, role: user.role },
    process.env.JWT_ACCESS_SECRET,
    { expiresIn: '15m' }
  );
  const refreshToken = jwt.sign(
    { id: user._id },
    process.env.JWT_REFRESH_SECRET,
    { expiresIn: '7d' }
  );
  return { accessToken, refreshToken };
};
EOF

# 6. Create RBAC Middleware
cat <<EOF > $ROOT/src/middleware/rbac.middleware.js
const Role = require('../models/Role');

exports.checkPermission = (permission) => {
  return async (req, res, next) => {
    try {
      const role = await Role.findOne({ name: req.user.role });
      if (!role || !role.permissions.includes(permission)) {
        return res.status(403).json({ message: "Forbidden: Insufficient Permissions" });
      }
      next();
    } catch (err) {
      res.status(500).json({ message: "RBAC Error" });
    }
  };
};
EOF

# 7. Create Passport Config (OAuth)
cat <<EOF > $ROOT/src/config/passport.js
const passport = require('passport');
const GoogleStrategy = require('passport-google-oauth20').Strategy;
const GitHubStrategy = require('passport-github2').Strategy;
const User = require('../models/User');

const strategyCallback = async (accessToken, refreshToken, profile, done) => {
  try {
    let user = await User.findOne({ email: profile.emails[0].value });
    if (!user) {
      user = await User.create({
        email: profile.emails[0].value,
        provider: profile.provider,
        providerId: profile.id,
        role: 'user'
      });
    }
    return done(null, user);
  } catch (err) {
    return done(err, null);
  }
};

passport.use(new GoogleStrategy({
  clientID: process.env.GOOGLE_CLIENT_ID,
  clientSecret: process.env.GOOGLE_CLIENT_SECRET,
  callbackURL: "/api/auth/google/callback"
}, strategyCallback));

passport.use(new GitHubStrategy({
  clientID: process.env.GITHUB_CLIENT_ID,
  clientSecret: process.env.GITHUB_CLIENT_SECRET,
  callbackURL: "/api/auth/github/callback"
}, strategyCallback));
EOF

# 8. Create Auth Controller
cat <<EOF > $ROOT/src/controllers/auth.controller.js
const User = require('../models/User');
const bcrypt = require('bcryptjs');
const { generateTokens } = require('../services/token.service');
const jwt = require('jsonwebtoken');

exports.register = async (req, res) => {
  const { email, password } = req.body;
  const hashed = await bcrypt.hash(password, 10);
  const user = await User.create({ email, password: hashed });
  res.status(201).json({ message: "User created" });
};

exports.loginSuccess = (req, res) => {
  const tokens = generateTokens(req.user);
  res.cookie('refreshToken', tokens.refreshToken, { httpOnly: true, secure: true });
  res.json({ accessToken: tokens.accessToken });
};

exports.refreshToken = (req, res) => {
  const token = req.cookies.refreshToken;
  if (!token) return res.sendStatus(401);
  jwt.verify(token, process.env.JWT_REFRESH_SECRET, (err, decoded) => {
    if (err) return res.sendStatus(403);
    const accessToken = jwt.sign({ id: decoded.id }, process.env.JWT_ACCESS_SECRET, { expiresIn: '15m' });
    res.json({ accessToken });
  });
};

exports.logout = (req, res) => {
  res.clearCookie('refreshToken');
  res.json({ message: "Logged out" });
};
EOF

# 9. Create Routes
cat <<EOF > $ROOT/src/routes/auth.routes.js
const router = require('express').Router();
const passport = require('passport');
const authCtrl = require('../controllers/auth.controller');

router.post('/register', authCtrl.register);
router.post('/refresh', authCtrl.refreshToken);
router.post('/logout', authCtrl.logout);

// Google
router.get('/google', passport.authenticate('google', { scope: ['profile', 'email'] }));
router.get('/google/callback', passport.authenticate('google', { session: false }), authCtrl.loginSuccess);

// GitHub
router.get('/github', passport.authenticate('github', { scope: ['user:email'] }));
router.get('/github/callback', passport.authenticate('github', { session: false }), authCtrl.loginSuccess);

module.exports = router;
EOF

# 10. Create App Entry Point
cat <<EOF > $ROOT/src/app.js
require('dotenv').config();
const express = require('express');
const passport = require('passport');
const cookieParser = require('cookie-parser');
const authRoutes = require('./routes/auth.routes');
require('./config/passport');

const app = express();
app.use(express.json());
app.use(cookieParser());
app.use(passport.initialize());

app.use('/api/auth', authRoutes);

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log('Auth Microservice running on port ' + PORT));
EOF

echo "✅ Auth Service created successfully in /$ROOT"
echo "👉 Run 'cd $ROOT && npm install' to begin."