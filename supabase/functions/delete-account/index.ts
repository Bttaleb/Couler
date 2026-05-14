/// Deletes the authenticated user after wiping public-schema rows and `{userId}/` storage prefixes.
/// Requires migration `admin_delete_account_data`. Deploy with JWT verification enabled (Dashboard → Edge Functions → delete-account → Enforce JWT).

import { createClient } from "npm:@supabase/supabase-js@2";

type SupabaseLike = ReturnType<typeof createClient>;

async function emptyStoragePrefix(admin: SupabaseLike, bucket: string, prefix: string) {
  const { data: entries, error } = await admin.storage.from(bucket).list(prefix, { limit: 500 });
  if (error || !entries?.length) return;

  const filePaths: string[] = [];

  for (const entry of entries) {
    const full = `${prefix}/${entry.name}`;
    if (entry.metadata) {
      filePaths.push(full);
    } else {
      await emptyStoragePrefix(admin, bucket, full);
    }
  }

  if (filePaths.length) {
    await admin.storage.from(bucket).remove(filePaths);
  }
}

Deno.serve(async (req) => {
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ ok: false, error: "Method not allowed" }), {
      status: 405,
      headers: { "Content-Type": "application/json" },
    });
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) {
    return new Response(JSON.stringify({ ok: false, error: "Missing Authorization bearer token" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const jwt = authHeader.slice("Bearer ".length).trim();

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceRole = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(supabaseUrl, serviceRole, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: authData, error: authErr } = await admin.auth.getUser(jwt);
  if (authErr || !authData.user) {
    return new Response(
      JSON.stringify({ ok: false, error: authErr?.message ?? "Invalid or expired session" }),
      {
        status: 401,
        headers: { "Content-Type": "application/json" },
      },
    );
  }

  const userId = authData.user.id;

  const { error: rpcErr } = await admin.rpc("admin_delete_account_data", {
    p_user_id: userId,
  });

  if (rpcErr) {
    return new Response(JSON.stringify({ ok: false, error: rpcErr.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  const buckets = ["mood-boards", "fabric-swatches", "fitting-photos", "sketches"] as const;

  try {
    for (const bucket of buckets) {
      await emptyStoragePrefix(admin, bucket, userId);
    }
  } catch (e) {
    console.warn("Storage cleanup incomplete:", e);
  }

  const { error: delErr } = await admin.auth.admin.deleteUser(userId);
  if (delErr) {
    return new Response(JSON.stringify({ ok: false, error: delErr.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  return new Response(JSON.stringify({ ok: true }), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
});
