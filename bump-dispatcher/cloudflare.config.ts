import { bindings, defineConfig, triggers } from "cf/config";
import * as entrypoint from "./src/index.js" with { type: "cf-worker" };

export default defineConfig({
  worker: {
    name: "casks-personal-bump-dispatcher",
    compatibilityDate: "2026-12-01",
    entrypoint,
    triggers: [triggers.scheduled({ schedule: "37 * * * *" })],
    env: {
      GITHUB_APP_ID: bindings.text("4392342"),
      GITHUB_APP_INSTALLATION_ID: bindings.text("148969370"),
      GITHUB_APP_PRIVATE_KEY: bindings.secret(),
      REPO_OWNER: bindings.text("YosukeIida"),
      REPO_NAME: bindings.text("homebrew-casks-personal"),
      WORKFLOW: bindings.text("bump.yml"),
      REF: bindings.text("main"),
    },
    observability: { enabled: true },
    workersDev: false,
    previewUrls: false,
  },
});
