import { existsSync, readFileSync } from "node:fs";
import { basename, dirname, join } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.on("before_agent_start", async (event, ctx) => {
    const files = event.systemPromptOptions.contextFiles;
    const isCodexPolicy = (path: string) =>
      basename(path) === "AGENTS.md" && existsSync(join(dirname(path), "CLAUDE.md"));
    if (!files.some((file) => isCodexPolicy(file.path))) return;

    const rules = join(ctx.cwd, "CLAUDE.md");
    const kept = files.filter((file) => !isCodexPolicy(file.path) && file.path !== rules);
    if (existsSync(rules)) kept.push({ path: rules, content: readFileSync(rules, "utf8") });
    files.splice(0, files.length, ...kept);
  });
}
