const API = "https://api.github.com";

function headers(token) {
  return {
    Accept: "application/vnd.github+json",
    Authorization: `Bearer ${token}`,
    "User-Agent": "casks-personal-bump-dispatcher",
    "X-GitHub-Api-Version": "2022-11-28",
  };
}

function base64url(bytes) {
  let s = "";
  for (const b of new Uint8Array(bytes)) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemToDer(pem) {
  if (!pem.includes("-----BEGIN PRIVATE KEY-----")) {
    throw new Error("GITHUB_APP_PRIVATE_KEY must be a PKCS#8 PEM (BEGIN PRIVATE KEY)");
  }
  const b64 = pem.replace(/-----(BEGIN|END) PRIVATE KEY-----/g, "").replace(/\s+/g, "");
  return Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
}

export async function appJwt(appId, pem, now = Math.floor(Date.now() / 1000)) {
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(pem),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const enc = new TextEncoder();
  const header = base64url(enc.encode(JSON.stringify({ alg: "RS256", typ: "JWT" })));
  const payload = base64url(
    enc.encode(JSON.stringify({ iat: now - 60, exp: now + 540, iss: String(appId) })),
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    enc.encode(`${header}.${payload}`),
  );
  return `${header}.${payload}.${base64url(signature)}`;
}

async function expectStatus(res, status, what) {
  if (res.status !== status) {
    throw new Error(`${what} failed: ${res.status} ${await res.text()}`);
  }
}

export async function dispatch(env, fetchImpl = fetch) {
  const jwt = await appJwt(env.GITHUB_APP_ID, env.GITHUB_APP_PRIVATE_KEY);
  const tokenRes = await fetchImpl(
    `${API}/app/installations/${env.GITHUB_APP_INSTALLATION_ID}/access_tokens`,
    {
      method: "POST",
      headers: headers(jwt),
      body: JSON.stringify({ repositories: [env.REPO_NAME], permissions: { actions: "write" } }),
    },
  );
  await expectStatus(tokenRes, 201, "installation token");
  const { token } = await tokenRes.json();

  const res = await fetchImpl(
    `${API}/repos/${env.REPO_OWNER}/${env.REPO_NAME}/actions/workflows/${env.WORKFLOW}/dispatches`,
    { method: "POST", headers: headers(token), body: JSON.stringify({ ref: env.REF }) },
  );
  await expectStatus(res, 204, "workflow_dispatch");
}

export default {
  async scheduled(_event, env, ctx) {
    ctx.waitUntil(dispatch(env));
  },
};
