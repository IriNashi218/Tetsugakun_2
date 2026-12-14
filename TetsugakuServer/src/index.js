import "dotenv/config";
import cors from "cors";
import express from "express";
import analyzeRouter from "./routes/analyze.js";

const app = express();
const port = Number(process.env.PORT) || 3000;

app.use(cors({ origin: false }));
app.use(express.json({ limit: "100kb" }));

app.get("/health", (_request, response) => {
  response.json({ ok: true });
});

app.use("/analyze", analyzeRouter);

app.use((error, _request, response, _next) => {
  console.error("Request failed");
  response.status(500).json({ error: "internal_server_error" });
});

app.listen(port, "127.0.0.1", () => {
  console.log(`TetsugakuServer listening on http://localhost:${port}`);
});
