
app.get("/", (_req, res) => {
  res.json({
    message: "Tech Up - Backend API is running",
    project: "Quan ly doi xe va bao duong van tai",
    status: "success",
    version: "1.0.0"
  });
});
