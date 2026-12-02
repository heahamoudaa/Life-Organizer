// Supabase Edge Function: keeps the Gemini API key on the server, never in the APK.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders() });
  }
  try {
    const { text } = await req.json();
    if (typeof text !== "string" || !text.trim()) {
      return Response.json({ error: "text is required" }, { status: 400, headers: corsHeaders() });
    }
    const key = Deno.env.get("GEMINI_API_KEY");
    if (!key) return Response.json({ error: "AI key is not configured" }, { status: 503, headers: corsHeaders() });

    const prompt = `Classify this user thought. Return ONLY JSON with keys category and cleanedText.
Allowed category values: idea, task, habit, quit_habit, challenge.
Keep the text in its original language. Do not invent dates or details.
Thought: ${text}`;

    const ai = await fetch(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=" + key,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: prompt }] }],
          generationConfig: { responseMimeType: "application/json", temperature: 0.2 },
        }),
      },
    );
    if (!ai.ok) {
      return Response.json({ error: "AI provider request failed" }, { status: 502, headers: corsHeaders() });
    }
    const payload = await ai.json();
    const output = payload.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!output) throw new Error("Empty AI response");
    const parsed = JSON.parse(output);
    const allowed = ["idea", "task", "habit", "quit_habit", "challenge"];
    const category = allowed.includes(parsed.category) ? parsed.category : "idea";
    return Response.json({
      category,
      cleanedText: typeof parsed.cleanedText === "string" ? parsed.cleanedText : text.trim(),
    }, { headers: corsHeaders() });
  } catch (_error) {
    return Response.json({ error: "Unable to organize thought" }, { status: 500, headers: corsHeaders() });
  }
});

function corsHeaders() {
  return {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Content-Type": "application/json",
  };
}
