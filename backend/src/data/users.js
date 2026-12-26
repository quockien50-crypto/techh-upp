const bcrypt = require("bcryptjs");

// Demo in-memory storage. Replace with a database (PostgreSQL/Supabase) for production.
const users = [
  {
    id: "user-driver-01",
    username: "taixe@gmail.com",
    driverName: "Nguyễn Văn Minh",
    passwordHash: bcrypt.hashSync("56502", 10),
    role: "driver"
  },
  {
    id: "user-driver-02",
    username: "taixe01",
    driverName: "Nguyễn Văn Minh",
    passwordHash: bcrypt.hashSync("12345678", 10),
    role: "driver"
  },
  {
    id: "user-admin-01",
    username: "admin",
    driverName: "Quản trị viên",
    passwordHash: bcrypt.hashSync("admin123", 10),
    role: "admin"
  }
];

module.exports = users;