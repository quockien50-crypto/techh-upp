

const app = require("./app");

const PORT = process.env.PORT || 3000;

app.get("/", (req, res) => {
  res.json({
    name: "Tech Up API - He thong quan ly doi xe va bao duong",
    version: "1.0.0",
    status: "Live"
  });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Server is running on port ${PORT}`);
});
