import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const MAX_ATTEMPTS = 3;

export default function (pi: ExtensionAPI) {
  let attempts = 0;

  pi.on("agent_before_settle", async (event, ctx) => {
    if (ctx.mode === "tui" || ctx.mode === "rpc") return;
    if (!ctx.getSystemPrompt().includes("Role: implementer")) return;
    if (attempts >= MAX_ATTEMPTS) return;

    const result = await pi.exec("make", ["check"], { cwd: ctx.cwd, timeout: 600_000, signal: ctx.signal });
    if (result.code === 0) return;

    attempts++;
    const output = `${result.stdout}\n${result.stderr}`.trim().split("\n").slice(-50).join("\n");
    return {
      entries: [
        ...event.entries,
        {
          type: "custom_message",
          customType: "quality-gate",
          content: `make check failed (attempt ${attempts}/${MAX_ATTEMPTS}). Fix before finishing:\n${output}`,
          display: false,
        },
      ],
      continue: true,
    };
  });
}
