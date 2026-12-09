
const express = require("express");
const cors = require("cors");

const authRoutes = require("./routes/auth.routes");
const adminRoutes = require("./routes/admin.routes");
const driverRoutes = require("./routes/driver.routes");
const vehicleRoutes = require("./routes/vehicles.routes");

const app = express();

app.use(cors());
app.use(express.json());

// Trang chủ
app.get("/", (_req, res) => {
  res.json({
    message: "Tech Up - Backend API is running",
    project: "Quan ly doi xe va bao duong van tai",
    status: "success",
    version: "1.0.0"
  });
});

// Kiểm tra trạng thái
app.get("/health", (_req, res) => {
  res.status(200).json({
    status: "OK",
    message: "Tech Up Backend is running",
    timestamp: new Date().toISOString()
  });
});

// Các API
app.use("/api/auth", authRoutes);
app.use("/api/admin", adminRoutes);
app.use("/api/driver", driverRoutes);
app.use("/api/vehicles", vehicleRoutes);

// Xử lý lỗi
app.use((err, _req, res, _next) => {
  console.error(err);

  res.status(err.status || 500).json({
    status: "error",
    message: err.status
      ? err.message
      : "Internal server error"
  });
});

module.exports = app;
