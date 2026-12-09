
const express = require("express");
const cors = require("cors");

const authRoutes = require("./routes/auth.routes");
const adminRoutes = require("./routes/admin.routes");
const driverRoutes = require("./routes/driver.routes");
const vehicleRoutes = require("./routes/vehicles.routes");

const app = express();

app.use(cors());
app.use(express.json());

// API trang chủ
app.get("/", (_req, res) => {
  res.json({
    message: "Tech Up - Backend API is running",
    project: "Quan ly doi xe va bao duong van tai",
    status: "success",
    version: "1.0.0",
    endpoints: [
      "/health",
      "/api/auth",
      "/api/admin",
      "/api/driver",
      "/api/vehicles"
    ]
  });
});

// API kiểm tra trạng thái
app.get("/health", (_req, res) => {
  res.status(200).json({
    status: "OK",
    message: "Tech Up Backend is running",
    timestamp: new Date().toISOString()
  });
});

// API xác thực
app.use("/api/auth", authRoutes);

// API quản trị viên
app.use("/api/admin", adminRoutes);

// API tài xế
app.use("/api/driver", driverRoutes);

// API quản lý phương tiện
app.use("/api/vehicles", vehicleRoutes);

// Xử lý lỗi tập trung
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
