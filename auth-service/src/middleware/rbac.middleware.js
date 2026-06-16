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
