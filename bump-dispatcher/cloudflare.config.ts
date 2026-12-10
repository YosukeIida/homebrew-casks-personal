import { bindings, defineConfig, triggers } from "cf/config";
import * as entrypoint from "./src/index.js" with { type: "cf-worker" };

export default defineConfig({
  worker: {
    name: "casks-personal-bump-dispatcher",
    compatibilityDate: "2026-12-01",
    entrypoint,
    triggers: [triggers.scheduled({ schedule: "37 * * * *" })],
    env: {
      REPO: bindings.text("YosukeIida/homebrew-casks-personal"),
      WORKFLOW: bindings.text("bump.yml"),
      REF: bindings.text("main"),
      GITHUB_TOKEN: bindings.secret(),
    },
    observability: { enabled: true },
    workersDev: false,
    previewUrls: false,
  },
});
