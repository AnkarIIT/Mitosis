// supabase/functions/generate-mindmap/index.ts
// Generate mind map from notebook content using Gemini
// Deploy: supabase functions deploy generate-mindmap --no-verify-jwt

import { serve } from 'https://deno.land/std@0.224.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

interface MindMapRequest {
  notebookId: string;
  question?: string;        // Optional focus question
  sourceIds?: string[];     // Optional source filter
  maxDepth?: number;        // Default 3
  maxNodes?: number;        // Default 50
}

interface MindMapNode {
  id: string;
  label: string;
  type: 'concept' | 'topic' | 'detail' | 'example';
  parentId?: string;
  children?: string[];
  citations?: string[];     // chunk IDs supporting this node
  level: number;            // 0 = root, 1 = main branch, etc.
}

interface MindMapResponse {
  nodes: MindMapNode[];
  edges: Array<{ from: string; to: string }>;
  rootId: string;
  metadata: {
    totalNodes: number;
    maxDepth: number;
    generatedAt: string;
  };
}

const GEMINI_API_KEY = Deno.env.get('GEMINI_API_KEY')!;
const GEMINI_MODEL = Deno.env.get('GEMINI_MODEL') ?? 'gemini-1.5-flash-latest';
const MAX_TOKENS = Number(Deno.env.get('MAX_TOKENS') ?? '4096');

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405, headers: corsHeaders });
  }

  try {
    // 1. Verify JWT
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

    // 2. Parse request
    const body: MindMapRequest = await req.json();
    const { notebookId, question, sourceIds, maxDepth = 3, maxNodes = 50 } = body;

    if (!notebookId) {
      return jsonResponse({ error: 'notebookId required' }, 400);
    }

    // 3. Rate limit check
    const rateLimited = await checkRateLimit(supabase, user.id);
    if (rateLimited) {
      return jsonResponse({ error: 'Daily mind map limit exceeded. Try again tomorrow.' }, 429);
    }

    // 4. Fetch relevant chunks from notebook
    const chunks = await fetchNotebookChunks(supabase, notebookId, sourceIds);
    if (chunks.length === 0) {
      return jsonResponse({ error: 'No indexed content in notebook' }, 400);
    }

    // 5. Build prompt for mind map generation
    const prompt = buildMindMapPrompt(chunks, question, maxDepth, maxNodes);

    // 6. Call Gemini
    const mindMapJson = await callGeminiForMindMap(prompt);

    // 7. Parse and validate
    const mindMap = parseMindMapResponse(mindMapJson, chunks, maxDepth, maxNodes);

    // 8. Log usage
    logUsage(supabase, user.id, notebookId, mindMap).catch(console.error);

    return jsonResponse(mindMap);

  } catch (error) {
    console.error('Mind map generation error:', error);
    return jsonResponse({ error: 'Internal server error' }, 500);
  }
});

async function fetchNotebookChunks(supabase: any, notebookId: string, sourceIds?: string[]) {
  let query = supabase
    .from('chunks')
    .select('id, source_id, page, ordinal, content')
    .eq('source_id', supabase.from('sources').select('id').eq('notebook_id', notebookId));

  if (sourceIds && sourceIds.length > 0) {
    query = query.in('source_id', sourceIds);
  }

  const { data, error } = await query.limit(200);
  if (error) throw error;
  return data || [];
}

function buildMindMapPrompt(chunks: any[], question: string | undefined, maxDepth: number, maxNodes: number): string {
  const sourceContent = chunks
    .slice(0, 30) // Limit context
    .map((c, i) => `[id=${c.id} page=${c.page}] ${c.content.substring(0, 500)}`)
    .join('\n\n');

  const focusInstruction = question
    ? `Focus the mind map on answering: "${question}"`
    : 'Create a comprehensive mind map covering all key concepts in the source material.';

  return `You are an expert educator creating a mind map for NEET students.
${focusInstruction}

SOURCE CHUNKS (cite these IDs in your nodes):
${sourceContent}

OUTPUT REQUIREMENTS:
1. Return ONLY valid JSON matching the MindMap schema below
2. Maximum ${maxNodes} nodes, maximum depth ${maxDepth}
3. Every node MUST have citations array with chunk IDs from the source
4. Node types: "concept" (main idea), "topic" (sub-topic), "detail" (supporting fact), "example"
5. Root node type must be "concept", level 0
6. No circular references, no orphan nodes

MINDMAP SCHEMA:
{
  "nodes": [
    {
      "id": "node_1",
      "label": "Photosynthesis",
      "type": "concept",
      "level": 0,
      "citations": ["src_1:1:0", "src_1:2:1"]
    },
    {
      "id": "node_2",
      "label": "Light Reactions",
      "type": "topic",
      "parentId": "node_1",
      "level": 1,
      "citations": ["src_1:1:0"]
    }
  ],
  "edges": [
    {"from": "node_1", "to": "node_2"}
  ],
  "rootId": "node_1"
}

IMPORTANT: 
- Use deterministic IDs like "node_1", "node_2", etc.
- Every parentId must reference an existing node id
- Citations must match chunk IDs from the source list exactly
- No markdown, no extra text, ONLY the JSON object`;
}

async function callGeminiForMindMap(prompt: string): Promise<string> {
  const url = `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent?key=${GEMINI_API_KEY}`;

  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [{ role: 'user', parts: [{ text: prompt }] }],
      generationConfig: {
        responseMimeType: 'application/json',
        maxOutputTokens: MAX_TOKENS,
        temperature: 0.3,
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

function parseMindMapResponse(jsonText: string, chunks: any[], maxDepth: number, maxNodes: number): any {
  try {
    const parsed = JSON.parse(jsonText);

    // Validate structure
    if (!parsed.nodes || !Array.isArray(parsed.nodes)) {
      throw new Error('Invalid nodes array');
    }
    if (!parsed.edges || !Array.isArray(parsed.edges)) {
      throw new Error('Invalid edges array');
    }
    if (!parsed.rootId) {
      throw new Error('Missing rootId');
    }

    // Filter valid citations
    const validChunkIds = new Set(chunks.map(c => c.id));
    for (const node of parsed.nodes) {
      if (node.citations) {
        node.citations = node.citations.filter((id: string) => validChunkIds.has(id));
      }
    }

    // Ensure root exists
    const rootExists = parsed.nodes.some((n: any) => n.id === parsed.rootId);
    if (!rootExists && parsed.nodes.length > 0) {
      parsed.rootId = parsed.nodes[0].id;
    }

    // Trim if exceeds limits
    if (parsed.nodes.length > maxNodes) {
      parsed.nodes = parsed.nodes.slice(0, maxNodes);
      const keptIds = new Set(parsed.nodes.map((n: any) => n.id));
      parsed.edges = parsed.edges.filter((e: any) => keptIds.has(e.from) && keptIds.has(e.to));
    }

    return {
      nodes: parsed.nodes,
      edges: parsed.edges,
      rootId: parsed.rootId,
      metadata: {
        totalNodes: parsed.nodes.length,
        maxDepth: Math.max(...parsed.nodes.map((n: any) => n.level || 0)),
        generatedAt: new Date().toISOString(),
      },
    };
  } catch (e) {
    console.error('Failed to parse mind map:', e, jsonText);
    // Fallback: create simple mind map from first chunk
    return createFallbackMindMap(chunks);
  }
}

function createFallbackMindMap(chunks: any[]): any {
  const nodes = chunks.slice(0, 10).map((c, i) => ({
    id: `node_${i + 1}`,
    label: c.content.substring(0, 80) + '...',
    type: i === 0 ? 'concept' : 'detail',
    level: i === 0 ? 0 : 1,
    parentId: i === 0 ? undefined : 'node_1',
    citations: [c.id],
  }));

  const edges = nodes.slice(1).map(n => ({ from: 'node_1', to: n.id }));

  return {
    nodes,
    edges,
    rootId: 'node_1',
    metadata: {
      totalNodes: nodes.length,
      maxDepth: 1,
      generatedAt: new Date().toISOString(),
      fallback: true,
    },
  };
}

async function checkRateLimit(supabase: any, userId: string): Promise<boolean> {
  const today = new Date().toISOString().split('T')[0];
  const { data, error } = await supabase
    .from('rate_limits')
    .select('count')
    .eq('user_id', userId)
    .eq('date', today)
    .eq('feature', 'mindmap')
    .single();

  if (error && error.code !== 'PGRST116') {
    console.error('Rate limit check error:', error);
    return false;
  }

  const count = data?.count ?? 0;
  const DAILY_LIMIT = Number(Deno.env.get('DAILY_MINDMAP_LIMIT') ?? '10');

  if (count >= DAILY_LIMIT) return true;

  await supabase.from('rate_limits').upsert({
    user_id: userId,
    date: today,
    feature: 'mindmap',
    count: count + 1,
  });

  return false;
}

async function logUsage(supabase: any, userId: string, notebookId: string, mindMap: any) {
  await supabase.from('mindmap_logs').insert({
    user_id: userId,
    notebook_id: notebookId,
    nodes_count: mindMap.metadata.totalNodes,
    max_depth: mindMap.metadata.maxDepth,
    fallback: mindMap.metadata.fallback || false,
    created_at: new Date().toISOString(),
  });
}

function jsonResponse(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}