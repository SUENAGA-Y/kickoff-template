import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const CODE_FILE = /\.(java|kt|ts|tsx|js|jsx|swift|dart)$/;
const TEST_FILE = /\/test\/|Tests?\.|\.test\.|\.spec\./;
const BAD_COMMENT = /^\s*\/\/\s*(TODO|FIXME|XXX)|^\s*\/\/.*[;{}]\s*$/;
const DISABLED_TEST = /@Disabled|@Ignore|\.skip\(|xit\(|xdescribe\(|assumeTrue\(false\)/;

function findLines(content: string, pattern: RegExp) {
  return content
    .split("\n")
    .map((line, index) => ({ line, number: index + 1 }))
    .filter(({ line }) => pattern.test(line))
    .map(({ line, number }) => `${number}:${line}`);
}

export default function (pi: ExtensionAPI) {
  pi.on("tool_result", async (event, ctx) => {
    if (event.isError || (event.toolName !== "edit" && event.toolName !== "write")) return;
    const path = String((event.input as { path?: unknown }).path ?? "");
    const fullPath = resolve(ctx.cwd, path);
    if (!existsSync(fullPath)) return;

    const content = readFileSync(fullPath, "utf8");
    const problems: string[] = [];

    if (CODE_FILE.test(path)) {
      const hits = findLines(content, BAD_COMMENT);
      if (hits.length) problems.push(`Remove TODO/FIXME and commented-out code in ${path}:`, ...hits);
    }
    if (TEST_FILE.test(path)) {
      const hits = findLines(content, DISABLED_TEST);
      if (hits.length) {
        problems.push(
          `Disabling tests is not allowed in ${path}. Fix the code or report why the test is wrong:`,
          ...hits,
        );
      }
    }

    if (!problems.length) return;
    return {
      content: [...event.content, { type: "text" as const, text: problems.join("\n") }],
      isError: true,
    };
  });
}
