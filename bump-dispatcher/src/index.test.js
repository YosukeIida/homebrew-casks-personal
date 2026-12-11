import assert from "node:assert/strict";
import { test } from "node:test";
import { appJwt, dispatch } from "./index.js";

const { privateKey, publicKey } = await crypto.subtle.generateKey(
  {
    name: "RSASSA-PKCS1-v1_5",
    modulusLength: 2048,
    publicExponent: new Uint8Array([1, 0, 1]),
    hash: "SHA-256",
  },
  true,
  ["sign", "verify"],
);
const der = Buffer.from(await crypto.subtle.exportKey("pkcs8", privateKey)).toString("base64");
const pem = `-----BEGIN PRIVATE KEY-----\n${der.match(/.{1,64}/g).join("\n")}\n-----END PRIVATE KEY-----\n`;

const env = {
  GITHUB_APP_ID: "123",
  GITHUB_APP_INSTALLATION_ID: "456",
  GITHUB_APP_PRIVATE_KEY: pem,
  REPO_OWNER: "o",
  REPO_NAME: "r",
  WORKFLOW: "bump.yml",
  REF: "main",
};

const decode = (s) => JSON.parse(Buffer.from(s, "base64url").toString());

test("App の JWT は RS256 で署名され，iss が App ID で有効期限が10分以内になる", async () => {
  const jwt = await appJwt("123", pem, 1000);
  const [h, p, sig] = jwt.split(".");
  assert.deepEqual(decode(h), { alg: "RS256", typ: "JWT" });
  assert.deepEqual(decode(p), { iat: 940, exp: 1540, iss: "123" });
  assert.ok(
    await crypto.subtle.verify(
      "RSASSA-PKCS1-v1_5",
      publicKey,
      Buffer.from(sig, "base64url"),
      new TextEncoder().encode(`${h}.${p}`),
    ),
  );
});

test("PKCS#1 の鍵は PKCS#8 が必要と伝えて断る", async () => {
  await assert.rejects(
    appJwt("123", "-----BEGIN RSA PRIVATE KEY-----\nAAAA\n-----END RSA PRIVATE KEY-----"),
    /PKCS#8/,
  );
});

test("installation token を repo と actions:write に絞って発行し，その token で workflow_dispatch を呼ぶ", async () => {
  const calls = [];
  await dispatch(env, async (url, init) => {
    calls.push({ url, init });
    return calls.length === 1
      ? Response.json({ token: "inst" }, { status: 201 })
      : new Response(null, { status: 204 });
  });
  assert.equal(calls[0].url, "https://api.github.com/app/installations/456/access_tokens");
  assert.match(calls[0].init.headers.Authorization, /^Bearer [\w-]+\.[\w-]+\.[\w-]+$/);
  assert.deepEqual(JSON.parse(calls[0].init.body), {
    repositories: ["r"],
    permissions: { actions: "write" },
  });
  assert.equal(calls[1].url, "https://api.github.com/repos/o/r/actions/workflows/bump.yml/dispatches");
  assert.equal(calls[1].init.headers.Authorization, "Bearer inst");
  assert.deepEqual(JSON.parse(calls[1].init.body), { ref: "main" });
});

test("token の発行が 201 でなければ，workflow_dispatch を呼ばずに失敗する", async () => {
  let n = 0;
  await assert.rejects(
    dispatch(env, async () => {
      n++;
      return new Response("Bad credentials", { status: 401 });
    }),
    /installation token failed: 401 Bad credentials/,
  );
  assert.equal(n, 1);
});

test("workflow_dispatch が 204 でなければ失敗する", async () => {
  let n = 0;
  await assert.rejects(
    dispatch(env, async () =>
      ++n === 1
        ? Response.json({ token: "inst" }, { status: 201 })
        : new Response("Resource not accessible by integration", { status: 403 }),
    ),
    /workflow_dispatch failed: 403/,
  );
});
