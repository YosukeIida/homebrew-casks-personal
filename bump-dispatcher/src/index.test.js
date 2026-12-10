import assert from "node:assert/strict";
import { test } from "node:test";
import { dispatch } from "./index.js";

const env = { REPO: "o/r", WORKFLOW: "bump.yml", REF: "main", GITHUB_TOKEN: "t" };

test("bump.yml の workflow_dispatch を main に対して呼ぶ", async () => {
  let call;
  await dispatch(env, async (url, init) => {
    call = { url, init };
    return new Response(null, { status: 204 });
  });
  assert.equal(call.url, "https://api.github.com/repos/o/r/actions/workflows/bump.yml/dispatches");
  assert.equal(call.init.method, "POST");
  assert.equal(call.init.headers.Authorization, "Bearer t");
  assert.deepEqual(JSON.parse(call.init.body), { ref: "main" });
});

test("204 以外の応答は失敗として投げる", async () => {
  await assert.rejects(
    dispatch(env, async () => new Response("Bad credentials", { status: 401 })),
    /401 Bad credentials/,
  );
});
