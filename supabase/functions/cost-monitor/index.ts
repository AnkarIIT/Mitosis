// supabase/functions/cost-monitor/index.ts
// Cost monitoring dashboard for the notebook-chat Edge Function
// Deploy: supabase functions deploy cost-monitor

import { serve } from 'https://deno.land/std@0.224.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, OPTIONS',
};

interface CostMetrics {
  totalRequests: number;
  totalTokens: number;
  totalCostUsd: number;
  requestsByMode: Record<string, number>;
  tokensByMode: Record<string, number>;
  costByMode: Record<string, number>;
  avgTokensPerRequest: number;
  avgCostPerRequest: number;
  dailyBreakdown: Array<{
    date: string;
    requests: number;
    tokens: number;
    costUsd: number;
  }>;
  topUsers: Array<{
    userId: string;
    requests: number;
    tokens: number;
    costUsd: number;
  }>;
}

// Pricing: Gemini 1.5 Flash pricing (adjust as needed)
const PRICING = {
  input: 0.075 / 1_000_000,   // $0.075 per 1M input tokens
  output: 0.30 / 1_000_000,   // $0.30 per 1M output tokens
};

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'GET') {
    return new Response('Method not allowed', { status: 405, headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader?.startsWith('Bearer ')) {
      return new Response('Unauthorized', { status: 401, headers: corsHeaders });
    }

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
      { global: { headers: { Authorization: authHeader } } }
    );

    // Verify admin access (optional: check user role)
    const { data: { user }, error: authError } = await supabase.auth.getUser();
    if (authError || !user) {
      return new Response('Invalid token', { status: 401, headers: corsHeaders });
    }

    // Parse query params
    const url = new URL(req.url);
    const days = parseInt(url.searchParams.get('days') || '30');
    const limit = parseInt(url.searchParams.get('limit') || '10');

    const since = new Date();
    since.setDate(since.getDate() - days);
    const sinceIso = since.toISOString();

    // Fetch chat logs
    const { data: logs, error } = await supabase
      .from('chat_logs')
      .select('*')
      .gte('created_at', sinceIso)
      .order('created_at', { ascending: false });

    if (error) throw error;

    // Calculate metrics
    const metrics = calculateMetrics(logs || [], limit);

    return new Response(JSON.stringify(metrics), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (error) {
    console.error('Cost monitor error:', error);
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }
});

function calculateMetrics(logs: any[], limit: number): CostMetrics {
  const now = new Date();
  const dailyMap = new Map<string, { requests: number; tokens: number; costUsd: number }>();
  const userMap = new Map<string, { requests: number; tokens: number; costUsd: number }>();
  const modeMap = new Map<string, { requests: number; tokens: number; costUsd: number }>();

  let totalRequests = 0;
  let totalTokens = 0;
  let totalCostUsd = 0;

  for (const log of logs) {
    const inputTokens = estimateInputTokens(log.question, log.chunks_count || 0);
    const outputTokens = estimateOutputTokens(log.segments_count || 0);
    const totalLogTokens = inputTokens + outputTokens;
    const costUsd = calculateCost(inputTokens, outputTokens);

    totalRequests++;
    totalTokens += totalLogTokens;
    totalCostUsd += costUsd;

    // Daily breakdown
    const date = log.created_at.split('T')[0];
    const daily = dailyMap.get(date) || { requests: 0, tokens: 0, costUsd: 0 };
    daily.requests++;
    daily.tokens += totalLogTokens;
    daily.costUsd += costUsd;
    dailyMap.set(date, daily);

    // User breakdown
    const user = userMap.get(log.user_id) || { requests: 0, tokens: 0, costUsd: 0 };
    user.requests++;
    user.tokens += totalLogTokens;
    user.costUsd += costUsd;
    userMap.set(log.user_id, user);

    // Mode breakdown
    const mode = log.mode || 'unknown';
    const modeData = modeMap.get(mode) || { requests: 0, tokens: 0, costUsd: 0 };
    modeData.requests++;
    modeData.tokens += totalLogTokens;
    modeData.costUsd += costUsd;
    modeMap.set(mode, modeData);
  }

  // Build daily breakdown (sorted by date desc)
  const dailyBreakdown = Array.from(dailyMap.entries())
    .map(([date, data]) => ({ date, ...data }))
    .sort((a, b) => b.date.localeCompare(a.date));

  // Top users
  const topUsers = Array.from(userMap.entries())
    .map(([userId, data]) => ({ userId, ...data }))
    .sort((a, b) => b.costUsd - a.costUsd)
    .slice(0, 10);

  // Mode breakdown
  const requestsByMode: Record<string, number> = {};
  const tokensByMode: Record<string, number> = {};
  const costByMode: Record<string, number> = {};

  for (const [mode, data] of modeMap.entries()) {
    requestsByMode[mode] = data.requests;
    tokensByMode[mode] = data.tokens;
    costByMode[mode] = parseFloat(data.costUsd.toFixed(4));
  }

  return {
    totalRequests,
    totalTokens,
    totalCostUsd: parseFloat(totalCostUsd.toFixed(4)),
    requestsByMode,
    tokensByMode,
    costByMode,
    avgTokensPerRequest: totalRequests > 0 ? Math.round(totalTokens / totalRequests) : 0,
    avgCostPerRequest: totalRequests > 0 ? parseFloat((totalCostUsd / totalRequests).toFixed(6)) : 0,
    dailyBreakdown,
    topUsers,
  };
}

function estimateInputTokens(question: string, chunksCount: number): number {
  // Rough estimate: question ~50 tokens, each chunk ~400 tokens
  return 50 + chunksCount * 400;
}

function estimateOutputTokens(segmentsCount: number): number {
  // Rough estimate: each segment ~100 tokens
  return segmentsCount * 100;
}

function calculateCost(inputTokens: number, outputTokens: number): number {
  return inputTokens * PRICING.input + outputTokens * PRICING.output;
}