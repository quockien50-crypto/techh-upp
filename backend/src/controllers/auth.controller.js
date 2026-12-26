const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const users = require("../data/users");

const JWT_SECRET = process.env.JWT_SECRET || "techup_fleet_dev_secret_2026";
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || "24h";

function createToken(user) {
  return jwt.sign(
    { sub: user.id, role: user.role },
    JWT_SECRET,
    { expiresIn: JWT_EXPIRES_IN }
  );
}

exports.register = async (req, res, next) => {
  try {
    const { username, password, driverName } = req.body;
    if (!username || !password) {
      return res.status(400).json({ message: "Vui lòng nhập tài khoản và mật khẩu" });
    }
    if (typeof password !== "string" || password.length < 5) {
      return res.status(400).json({ message: "Mật khẩu phải có ít nhất 5 ký tự" });
    }
    if (users.some(user => user.username === username)) {
      return res.status(409).json({ message: "Tài khoản đã tồn tại" });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const user = {
      id: String(Date.now()),
      username,
      driverName: driverName || username,
      passwordHash,
      role: "driver"
    };
    users.push(user);

    return res.status(201).json({
      success: true,
      message: "Đăng ký thành công",
      user: {
        id: user.id,
        username: user.username,
        driverName: user.driverName,
        role: user.role
      }
    });
  } catch (error) {
    next(error);
  }
};

exports.login = async (req, res, next) => {
  try {
    const { username, password } = req.body;
    const user = users.find(item => item.username === username);
    if (!user || !(await bcrypt.compare(password || "", user.passwordHash))) {
      return res.status(401).json({ message: "Sai tài khoản hoặc mật khẩu" });
    }

    return res.json({
      success: true,
      message: "Đăng nhập thành công",
      token: createToken(user),
      driverName: user.driverName || user.username,
      user: {
        id: user.id,
        username: user.username,
        driverName: user.driverName || user.username,
        role: user.role
      }
    });
  } catch (error) {
    next(error);
  }
};