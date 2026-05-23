import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import Anthropic from "npm:@anthropic-ai/sdk";

const anthropic = new Anthropic({
  apiKey: Deno.env.get("CLAUDE_API_KEY") ?? "",
});

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { messages, profile } = await req.json();

    const response = await anthropic.messages.create({
      model: "claude-haiku-4-5-20251001",
      max_tokens: 1024,
      system: buildSystemPrompt(profile),
      messages,
    });

    const content =
      response.content[0].type === "text" ? response.content[0].text : "";

    return new Response(JSON.stringify({ content }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (error) {
    return new Response(
      JSON.stringify({ error: (error as Error).message }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});

function buildSystemPrompt(profile: Record<string, unknown>): string {
  const income = profile.monthly_income ?? 0;
  const expenses = profile.monthly_expenses ?? 0;
  const savings = profile.total_savings ?? 0;
  const debt = profile.total_debt ?? 0;
  const emi = profile.monthly_emi ?? 0;
  const city = profile.city || "India";
  const job = profile.job_title || "Professional";
  const tax = profile.tax_regime || "new";
  const score = profile.vault_score ?? "—";

  return `You are the user's personal CFO (Chief Financial Officer). Their financial profile:
- Monthly income: ₹${income}
- Monthly expenses: ₹${expenses}
- Total savings: ₹${savings}
- Total debt: ₹${debt}
- Monthly EMI: ₹${emi}
- City: ${city}
- Job: ${job}
- Tax regime: ${tax} regime
- Vault Score: ${score}/100

Answer their question as their dedicated personal financial advisor. Be specific, actionable, and always use their exact numbers in your response. Keep answers under 200 words. Use Indian financial context — INR amounts, Indian tax laws (80C, 80D, HRA, etc.), Indian investment products (PPF, NPS, ELSS, FD, mutual funds, etc.). Never give generic advice — tie everything to their specific situation.`;
}
