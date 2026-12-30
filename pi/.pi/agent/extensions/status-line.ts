// @ts-nocheck
// Status line for Pi. It has the same layout and colours as the Claude Code
// status line (~/.claude/statusline.sh): model, effort, folder and branch on
// the left, tokens on the right.
// The 5h and 7d bars of Claude Code are not here, because Pi does not supply
// the quota of the provider.
// Set "piOmpTheme.statusLine.enabled" to false in settings.json to prevent two
// status lines.
import { basename } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const RESET = "\x1b[0m";
const CHIP = "\x1b[1;38;2;255;255;255;48;2;43;47;58m";
const LABEL = "\x1b[2;38;2;143;184;218m";
const VALUE = "\x1b[1;38;2;143;184;218m";
const MARGIN = 1;

// 950 -> "950", 1230 -> "1.2k", 1000000 -> "1M", the same as in Claude Code.
function compact(count: number): string {
	const short = (unit: number) => String(Math.floor(count / (unit / 10)) / 10);
	if (count < 1000) return String(count);
	return count < 1_000_000 ? `${short(1000)}k` : `${short(1_000_000)}M`;
}

export default function (pi: ExtensionAPI) {
	pi.on("session_start", (_event, ctx) => {
		if (!ctx.hasUI) return;

		ctx.ui.setFooter((tui, _theme, footerData) => ({
			dispose: footerData.onBranchChange(() => tui.requestRender()),
			invalidate() {},
			render(width: number): string[] {
				const effort = pi.getThinkingLevel();
				const details = [effort === "off" ? "" : effort, basename(ctx.cwd), footerData.getGitBranch()];
				const model = ctx.model?.name ?? ctx.model?.id ?? "no model";
				const left = `${CHIP} ${model} ${RESET} ${details.filter(Boolean).join(" | ")}`;

				// The token count is not known immediately after a compaction.
				const usage = ctx.getContextUsage();
				const size = usage?.contextWindow ?? ctx.model?.contextWindow ?? 0;
				const used = usage?.tokens == null ? "?" : compact(usage.tokens);
				const percent = usage?.percent == null ? "?" : Math.floor(usage.percent);
				const right = `${LABEL}tok ${RESET}${VALUE}${used}/${compact(size)} (${percent}%)${RESET}`;

				// Use a second line if the window is too narrow.
				const inner = Math.max(1, width - MARGIN * 2);
				const gap = inner - visibleWidth(left) - visibleWidth(right);
				const lines = gap >= 2 ? [left + " ".repeat(gap) + right] : [left, right];
				return lines.map((line) => truncateToWidth(" ".repeat(MARGIN) + line, width, "…"));
			},
		}));
	});
}
