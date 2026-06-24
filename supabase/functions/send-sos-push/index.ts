import { createClient } from "npm:@supabase/supabase-js@2";
import { GoogleAuth } from "npm:google-auth-library@9";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      status: 204,
      headers: corsHeaders,
    });
  }

  try {
    const { sos } = await req.json();

    if (!sos) {
      return new Response(
        JSON.stringify({ error: "Missing sos payload" }),
        {
          status: 400,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
          },
        },
      );
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!supabaseUrl || !serviceRoleKey) {
      return new Response(
        JSON.stringify({
          error: "Missing Supabase environment secrets",
        }),
        {
          status: 500,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
          },
        },
      );
    }

    const supabaseAdmin = createClient(
      supabaseUrl,
      serviceRoleKey,
    );

    const title = `${sos.user_name ?? "QuickAid User"} - ${
      sos.emergency_title ?? "Emergency Report"
    }`;

    const body = "Respond & View Details";

    await supabaseAdmin.from("notifications").insert({
      sos_id: sos.id,
      sender_id: sos.user_id,
      title,
      body,
    });

    const { data: devices, error: deviceError } = await supabaseAdmin
      .from("user_devices")
      .select("fcm_token,user_id")
      .neq("user_id", sos.user_id);

    if (deviceError) {
      return new Response(
        JSON.stringify({ error: deviceError.message }),
        {
          status: 400,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
          },
        },
      );
    }

    if (!devices || devices.length === 0) {
      return new Response(
        JSON.stringify({
          message: "Notification saved, but no receiver devices found",
        }),
        {
          status: 200,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
          },
        },
      );
    }

    const firebaseProjectId = Deno.env.get("FIREBASE_PROJECT_ID");
    const serviceAccountText = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");

    if (!firebaseProjectId || !serviceAccountText) {
      return new Response(
        JSON.stringify({
          error: "Missing Firebase secrets",
        }),
        {
          status: 500,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
          },
        },
      );
    }

    const auth = new GoogleAuth({
      credentials: JSON.parse(serviceAccountText),
      scopes: ["https://www.googleapis.com/auth/firebase.messaging"],
    });

    const client = await auth.getClient();
    const accessToken = await client.getAccessToken();

    const results = [];

    for (const device of devices) {
      const response = await fetch(
        `https://fcm.googleapis.com/v1/projects/${firebaseProjectId}/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken.token}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token: device.fcm_token,
              notification: {
                title,
                body,
              },
              data: {
                type: "sos_alert",
                sos_id: String(sos.id),
              },
              android: {
                priority: "HIGH",
                notification: {
                  sound: "default",
                },
              },
            },
          }),
        },
      );

      results.push({
        user_id: device.user_id,
        status: response.status,
        result: await response.text(),
      });
    }

    return new Response(
      JSON.stringify({
        message: "Notification saved and push attempted",
        results,
      }),
      {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({
        error: String(error),
      }),
      {
        status: 500,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      },
    );
  }
});