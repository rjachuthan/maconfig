// @ts-nocheck
import { spawn } from "node:child_process";

/**
 * Notify Rex when a Pi interactive session starts, matching the Claude Code
 * SessionStart hook (`rex __internal session-start --agent claude`).
 * Silently no-ops when `rex` is not on PATH or returns an error.
 */
export default function (pi) {
  pi.on("session_start", (_event, ctx) => {
    if (ctx?.mode !== "tui") {
      return;
    }

    try {
      const child = spawn("rex", ["__internal", "session-start", "--agent", "pi"], {
        stdio: "ignore",
        detached: true,
      });
      child.on("error", () => {
        // Ignore ENOENT when rex is not installed or not in PATH
      });
      child.unref();
    } catch {
      // Ignore spawn errors
    }
  });
}
