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
