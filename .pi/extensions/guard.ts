import { existsSync } from "node:fs";
import { basename, relative, resolve } from "node:path";
import { type ExtensionAPI, type ExtensionContext, isToolCallEventType } from "@earendil-works/pi-coding-agent";

const PROTECTED = [
  ".env",
  ".git/",
  "gradle/wrapper/",
  ".claude/hooks/",
  ".claude/settings.json",
  ".pi/extensions/",
  ".pi/settings.json",
];
const MIGRATION_DIRS = ["db/migration/", "prisma/migrations/", "drizzle/", "migrations/"];
const BASH_WRITE =
  /(^|[^-])>|sed\s+(-[a-zA-Z]*\s+)*-i|perl\s+-[a-z]*i|(^|[;&|\s])(tee|mv|cp|rm|touch|truncate|install)\s/;
const BASH_DENY = [
  /git\s+push\s+(.*\s)?(--force|-f)(\s|$)/,
  /(^|[;&|\s])rm\s+-rf\s/,
  /(^|[;&|\s])sudo\s/,
];
const GIT_PUSH = /(^|[;&|\s])git\s+push(\s|$)/;

const isMain = (ctx: ExtensionContext) => ctx.mode === "tui" || ctx.mode === "rpc";

const toRelative = (ctx: ExtensionContext, path: string) =>
  relative(ctx.cwd, resolve(ctx.cwd, path)).replaceAll("\\", "/");

function checkFileChange(ctx: ExtensionContext, path: string) {
  const rel = toRelative(ctx, path);
  const hit = PROTECTED.find((pattern) => rel.includes(pattern));
  if (hit) return `Blocked: ${rel} is protected (${hit}). Ask the user if this change is required.`;
  if (MIGRATION_DIRS.some((dir) => rel.includes(dir)) && existsSync(resolve(ctx.cwd, path))) {
    return `Blocked: ${rel} is an existing migration. Add a new one instead.`;
  }
  if (isMain(ctx) && !rel.startsWith("docs/")) {
    return `Main session must not edit code (${rel}). Delegate to a subagent.`;
  }
  return undefined;
}

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", async (event, ctx) => {
    if (isToolCallEventType("read", event) && basename(event.input.path).startsWith(".env")) {
      return { block: true, reason: "Reading .env files is not allowed." };
    }

    if (isToolCallEventType("edit", event) || isToolCallEventType("write", event)) {
      const reason = checkFileChange(ctx, event.input.path);
      if (reason) return { block: true, reason };
      return;
    }

    if (!isToolCallEventType("bash", event)) return;
    const command = event.input.command;

    if (BASH_DENY.some((pattern) => pattern.test(command))) {
      return { block: true, reason: `Command not allowed: ${command}` };
    }

    if (isMain(ctx)) {
      const stripped = command.replace(/[0-9&]*>>?\s*\/dev\/null/g, "").replace(/[0-9]>&[0-9]/g, "");
      if (BASH_WRITE.test(stripped)) {
        return {
          block: true,
          reason:
            "Main session must not modify files through bash. Use edit/write for docs/, and delegate code changes to a subagent.",
        };
      }
    }

    if (GIT_PUSH.test(command)) {
      const ok = ctx.hasUI && (await ctx.ui.confirm("git push", command));
      if (!ok) return { block: true, reason: "git push needs user approval." };
    }
  });
}
