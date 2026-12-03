// supabase/functions/notebook-chat/index.ts
// Deploy: supabase functions deploy notebook-chat --no-verify-jwt

import { serve } from 'https://deno.land/std@0.224.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

interface ChatRequest {
  notebookId: string;
  question: string;
  mode: 'source' | 'applied' | 'general';
  chunks: Array<{
    id: string;
    page: number;
    text: string;
  }>;
  sourceIds?: string[];
}

interface ChatResponse {
  mode: 'source' | 'applied' | 'general';
  segments: Array<{
    text: string;
    citations: string[];  // chunk IDs
  }>;
  generalNote: string | null;
  notInSource: boolean;
}

const GEMINI_API_KEY = Deno.env.get('GEMINI_API_KEY')!;
const GEMINI_MODEL = Deno.env.get('GEMINI_MODEL') ?? 'gemini-1.5-flash-latest';
const MAX_TOKENS = Number(Deno.env.get('MAX_TOKENS') ?? '2048');

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405, headers: corsHeaders });
  }

  try {
    // 1. Verify JWT (Supabase auth)
    const authHeader = req.headers.get('Authorization');
    if (!authHeader?.startsWith('Bearer ')) {
      return jsonResponse({ error: 'Missing or invalid authorization' }, 401);
    }

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: authHeader } } }
    );

    const { data: { user }, error: authError } = await supabase.auth.getUser();
    if (authError || !user) {
      return jsonResponse({ error: 'Invalid token' }, 401);
    }

    // 2. Rate limit check (per user per day)
    const rateLimited = await checkRateLimit(supabase, user.id);
    if (rateLimited) {
      return jsonResponse({ error: 'Daily limit exceeded. Try again tomorrow.' }, 429);
    }

    // 3. Parse request
    const body: ChatRequest = await req.json();
    const { notebookId, question, mode, chunks, sourceIds } = body;

    // Validate required fields
    if (!notebookId || !question || !mode || !chunks?.length) {
      return jsonResponse({ error: 'Missing required fields' }, 400);
    }

    // 4. Build prompt
    const prompt = buildPrompt(mode, chunks, question);

    // 5. Call Gemini API
    const geminiResponse = await callGemini(prompt);

    // 6. Parse and validate response
    const parsed = parseGeminiResponse(geminiResponse, chunks.map(c => c.id));

    // 7. Log usage (async, don't await)
    logUsage(supabase, user.id, notebookId, question, parsed).catch(console.error);

    return jsonResponse(parsed);

  } catch (error) {
    console.error('Edge function error:', error);
    return jsonResponse({ error: 'Internal server error' }, 500);
  }
});

function buildPrompt(mode: string, chunks: ChatRequest['chunks'], question: string): string {
  const sourceChunks = chunks.map((c, i) =>
    `[id=${c.id} page=${c.page}] ${c.text}`
  ).join('\n\n');

  const modeInstructions = {
    source: `You are a study tutor. Answer ONLY using the SOURCE CHUNKS provided.
Rules:
1. Every factual sentence MUST cite chunk IDs from SOURCE CHUNKS using [id=...] format.
2. If the answer is not in the chunks, set "not_in_source": true and do not guess.
3. Output ONLY valid JSON matching the schema. No markdown.
4. Never cite an ID that is not in the provided list.`,
    applied: `You are a study tutor. The user is asking a "what if" / applied reasoning question.
Use the SOURCE CHUNKS as your knowledge base, but reason beyond them.
Rules:
1. Base your reasoning on concepts from the chunks.
2. Cite relevant chunk IDs for factual premises.
3. Clearly distinguish what comes from source vs. your inference.
4. Set "mode": "applied" in response.
5. Output ONLY valid JSON.`,
    general: `The user's question cannot be answered from their sources.
Provide a helpful general knowledge answer.
Rules:
1. Start with "This information is not in your uploaded sources."
2. Then give a clear, accurate general answer.
3. Set "mode": "general" and "not_in_source": true.
4. Output ONLY valid JSON.`,
  };

  return `${modeInstructions[mode] ?? modeInstructions.source}

SOURCE CHUNKS:
${sourceChunks}

USER QUESTION: ${question}

RESPONSE SCHEMA:
{
  "mode": "source" | "applied" | "general",
  "segments": [
    { "text": "sentence with citation", "citations": ["chunk_id1", "chunk_id2"] }
  ],
  "general_note": "string or null",
  "not_in_source": boolean
}`;
}

async function callGemini(prompt: string): Promise<string> {
  const url = `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent?key=${GEMINI_API_KEY}`;

  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [{ role: 'user', parts: [{ text: prompt }] }],
      generationConfig: {
        responseMimeType: 'application/json',
        maxOutputTokens: MAX_TOKENS,
        temperature: 0.2,
      },
      safetySettings: [
        { category: 'HARM_CATEGORY_HARASSMENT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
        { category: 'HARM_CATEGORY_HATE_SPEECH', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
        { category: 'HARM_CATEGORY_SEXUALLY_EXPLICIT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
        { category: 'HARM_CATEGORY_DANGEROUS_CONTENT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
      ],
    }),
  });

  if (!response.ok) {
    const error = await response.text();
    throw new Error(`Gemini API error: ${response.status} ${error}`);
  }

  const data = await response.json();
  return data.candidates?.[0]?.content?.parts?.[0]?.text ?? '';
}

function parseGeminiResponse(text: string, validChunkIds: string[]): ChatResponse {
  try {
    const parsed = JSON.parse(text) as ChatResponse;

    // Validate mode
    if (!['source', 'applied', 'general'].includes(parsed.mode)) {
      throw new Error('Invalid mode');
    }

    // Validate segments
    if (!Array.isArray(parsed.segments)) {
      throw new Error('Missing segments');
    }

    // Filter out invalid citations
    for (const segment of parsed.segments) {
      if (segment.citations) {
        segment.citations = segment.citations.filter(id => validChunkIds.includes(id));
      }
    }

    // Source mode must have citations
    if (parsed.mode === 'source' && parsed.segments.every(s => !s.citations?.length)) {
      parsed.mode = 'general';
      parsed.notInSource = true;
      parsed.generalNote = 'The model could not find a source-grounded answer.';
    }

    return parsed;
  } catch (e) {
    console.error('Failed to parse Gemini response:', e, text);
    // Fallback response
    return {
      mode: 'general',
      segments: [{ text: 'Unable to generate a properly formatted answer. Please try again.', citations: [] }],
      generalNote: 'Response parsing failed.',
      notInSource: true,
    };
  }
}

async function checkRateLimit(supabase: any, userId: string): Promise<boolean> {
  const today = new Date().toISOString().split('T')[0];
  const { data, error } = await supabase
    .from('rate_limits')
    .select('count')
    .eq('user_id', userId)
    .eq('date', today)
    .single();

  if (error && error.code !== 'PGRST116') { // PGRST116 = no rows
    console.error('Rate limit check error:', error);
    return false; // Fail open
  }

  const count = data?.count ?? 0;
  const DAILY_LIMIT = Number(Deno.env.get('DAILY_CHAT_LIMIT') ?? '50');

  if (count >= DAILY_LIMIT) return true;

  // Increment counter
  await supabase.from('rate_limits').upsert({
    user_id: userId,
    date: today,
    count: count + 1,
  });

  return false;
}

async function logUsage(supabase: any, userId: string, notebookId: string, question: string, response: ChatResponse) {
  await supabase.from('chat_logs').insert({
    user_id: userId,
    notebook_id: notebookId,
    question: question.substring(0, 500),
    mode: response.mode,
    segments_count: response.segments.length,
    citations_count: response.segments.reduce((sum, s) => sum + (s.citations?.length ?? 0), 0),
    not_in_source: response.notInSource,
    created_at: new Date().toISOString(),
  });
}

function jsonResponse(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}