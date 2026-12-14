import { Router } from "express";
import { createMockAnalysis } from "../services/mockAnalysisService.js";
import { createOpenAIAnalysis } from "../services/openAIAnalysisService.js";

const router = Router();
const requiredStringFields = [
  "themeTitle",
  "themeQuestion",
  "responseType",
  "ageMode",
  "firstThought",
  "reason"
];

router.post("/", async (request, response) => {
  const missingFields = requiredStringFields.filter(
    (field) => typeof request.body?.[field] !== "string"
  );

  if (missingFields.length > 0 || typeof request.body?.confidenceLevel !== "number") {
    return response.status(400).json({
      error: "invalid_request",
      missingOrInvalidFields: [
        ...missingFields,
        ...(typeof request.body?.confidenceLevel === "number" ? [] : ["confidenceLevel"])
      ]
    });
  }

  if (process.env.OPENAI_API_KEY?.trim()) {
    try {
      const analysis = await createOpenAIAnalysis(request.body);
      return response.set("X-Tetsugaku-Analysis-Source", "openai").json(analysis);
    } catch {
      console.error("OpenAI analysis failed; using prepared hints.");
    }
  }

  return response.set("X-Tetsugaku-Analysis-Source", "prepared-hints").json(createMockAnalysis(request.body));
});

export default router;
