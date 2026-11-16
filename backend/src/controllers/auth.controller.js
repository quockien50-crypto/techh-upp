const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const users = require("../data/users");

function createToken(user) {
  return jwt.sign(
    { sub: user.id, role: user.role },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || "2h" }
  );
}

exports.register = async (req, res, next) => {
  try {
    const { username, password, role } = req.body;
    if (!username || !password) {
      return res.status(400).json({ message: "Username and password are required" });
    }
    if (typeof password !== "string" || password.length < 8) {
      return res.status(400).json({ message: "Password must contain at least 8 characters" });
    }
    if (users.some(user => user.username === username)) {
      return res.status(409).json({ message: "Username already exists" });
    }

    // Public registration is restricted to driver role.
    // Admin accounts should be created through a trusted administrative process.
    const passwordHash = await bcrypt.hash(password, 12);
    const user = {
      id: String(Date.now()),
      username,
      passwordHash,
      role: "driver"
    };
    users.push(user);

    return res.status(201).json({
      message: "Registration successful",
      user: { id: user.id, username: user.username, role: user.role }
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
      return res.status(401).json({ message: "Invalid username or password" });
    }

    return res.json({
      message: "Login successful",
      token: createToken(user),
      user: { id: user.id, username: user.username, role: user.role }
    });
  } catch (error) {
    next(error);
  }
};