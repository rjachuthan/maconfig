// @ts-nocheck
// Welcome card for the start of a Pi session. It replaces the card of
// pi-omp-theme, which has a maximum width of 100 columns and cuts its lists.
// This card uses the full width and wraps long lists, so no name is lost.
// Set "piOmpTheme.startup.mode" to "off" in settings.json to prevent two cards.
import { homedir } from "node:os";
import { type ExtensionAPI, getAgentDir, loadProjectContextFiles, VERSION } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const LOGO = [
	"████████████",
	"████████████",
	"████    ████",
	"████    ████",
	"████████    ████",
	"████████    ████",
	"████        ████",
	"████        ████",
];
const LOGO_WIDTH = 16;
const CORAL = "\x1b[38;2;240;144;130m";
const BLUE = "\x1b[38;2;80;155;185m";
const GOLD = "\x1b[38;2;240;192;85m";

const LEFT_WIDTH = 28;
const TWO_COLUMN_MIN = 90; // Below this width, the logo goes above the lists.
const TIPS = [
	["/", "commands"],
	["!", "bash"],
	["!!", "bash, not sent to model"],
];

const tilde = (path: string) => (path.startsWith(homedir()) ? `~${path.slice(homedir().length)}` : path);

function logoLines(): string[] {
	return LOGO.map((line, row) =>
		line.replace(/█+/g, (blocks, column) => {
			const top = row < 2 || (row < 4 && column >= 8);
			return `${top ? CORAL : column >= 12 ? GOLD : BLUE}${blocks}\x1b[39m`;
		}),
	);
}

function pad(text: string, width: number): string {
	const used = visibleWidth(text);
	return used > width ? truncateToWidth(text, width, "…") : text + " ".repeat(width - used);
}

function centre(text: string, width: number): string {
	const line = truncateToWidth(text, width, "…");
	const left = Math.floor((width - visibleWidth(line)) / 2);
	return pad(" ".repeat(left) + line, width);
}

// Puts the items on as many lines as necessary.
function wrap(items: string[], width: number, separator = ", "): string[] {
	const lines: string[] = [];
	let line = "";
	items.forEach((item, index) => {
		const part = index < items.length - 1 ? item + separator.trimEnd() : item;
		const next = line ? `${line} ${part}` : part;
		if (line && visibleWidth(next) > width) {
			lines.push(line);
			line = part;
		} else {
			line = next;
		}
	});
	if (line) lines.push(line);
	return lines;
}

function toolSource(info: any): string {
	const source = String(info?.source ?? "");
	if (!source || source === "builtin" || source === "sdk") return "core";
	if (source !== "local" && source !== "auto" && source !== "cli") return source.replace(/^npm:/, "");
	const file = String(info?.path ?? "").split(/[\\/]/).pop() ?? "";
	return file.replace(/\.[cm]?[jt]s$/, "") || source;
}

export default function (pi: ExtensionAPI) {
	let refresh = () => {};
	let model: any;
	let timer: ReturnType<typeof setTimeout> | undefined;

	pi.on("session_start", (_event, ctx) => {
		if (ctx.mode !== "tui") return;
		clearTimeout(timer);
		model = ctx.model;
		const cwd = ctx.cwd;
		let contextFiles: string[] = [];
		try {
			contextFiles = loadProjectContextFiles({ cwd, agentDir: getAgentDir() }).map((file) => tilde(file.path));
		} catch {}

		let cache: { width: number; lines: string[] } | undefined;

		const build = (theme: any, width: number): string[] => {
			const c = (color: string, text: string) => theme.fg(color, text);
			const twoColumns = width >= TWO_COLUMN_MIN;
			const rightWidth = twoColumns ? width - LEFT_WIDTH - 3 : width - 2;
			const inner = rightWidth - 4;

			const right: string[] = [];
			const section = (title: string, count?: number) => {
				right.push("", c("text", theme.bold(title)) + (count === undefined ? "" : c("dim", `  ${count}`)));
			};
			const list = (items: string[]) => {
				for (const line of wrap(items, inner - 2)) right.push(`  ${c("muted", line)}`);
			};

			right.push(...wrap(TIPS.map(([key, text]) => `${c("accent", key)} ${c("dim", text)}  `), inner, ""));

			const commands = pi.getCommands();
			const names = (source: string) =>
				commands.filter((command) => command.source === source).map((command) => command.name);

			if (contextFiles.length) {
				section("Context", contextFiles.length);
				list(contextFiles);
			}
			const prompts = names("prompt").map((name) => `/${name}`);
			if (prompts.length) {
				section("Prompts", prompts.length);
				list(prompts);
			}

			const active = new Set(pi.getActiveTools());
			const groups = new Map<string, string[]>();
			for (const tool of pi.getAllTools()) {
				if (!active.has(tool.name)) continue;
				const source = toolSource(tool.sourceInfo);
				groups.set(source, [...(groups.get(source) ?? []), tool.name]);
			}
			const providers = [...groups].sort(
				([a, x], [b, y]) => Number(b === "core") - Number(a === "core") || y.length - x.length || a.localeCompare(b),
			);
			section("Tools", active.size);
			// Put the tools below the provider name when there is not much room.
			const nameWidth = Math.max(0, ...providers.map(([name]) => visibleWidth(name)));
			const sideBySide = inner - nameWidth - 4 >= 40;
			for (const [name, tools] of providers) {
				const lines = wrap(tools, sideBySide ? inner - nameWidth - 4 : inner - 4);
				if (!sideBySide) right.push(`  ${c("text", name)}`);
				lines.forEach((line, index) => {
					const label = sideBySide ? `${pad(index === 0 ? name : "", nameWidth)}  ` : "  ";
					right.push(`  ${c("text", label)}${c("muted", line)}`);
				});
			}

			const skills = names("skill").map((name) => name.replace(/^skill:/, ""));
			if (skills.length) {
				section("Skills", skills.length);
				list(skills);
			}

			const leftWidth = twoColumns ? LEFT_WIDTH : rightWidth;
			const logoIndent = " ".repeat(Math.floor((leftWidth - LOGO_WIDTH) / 2));
			const left = [
				"",
				centre(c("text", theme.bold("Welcome!")), leftWidth),
				"",
				...logoLines().map((line) => logoIndent + line),
				"",
				centre(c("text", model?.name ?? model?.id ?? "No model"), leftWidth),
				centre(c("dim", model?.provider ?? ""), leftWidth),
				"",
				centre(c("dim", tilde(cwd).length > leftWidth - 2 ? `…/${cwd.split(/[\\/]/).pop()}` : tilde(cwd)), leftWidth),
			];

			const edge = (text: string) => c("border", text);
			const label = ` Pi v${VERSION} `;
			const top = edge("╭───") + c("dim", label) + edge(`${"─".repeat(Math.max(0, width - 5 - label.length))}╮`);
			const bottom = edge(`╰${"─".repeat(width - 2)}╯`);
			const cell = (text: string) => `  ${pad(text, inner)}  `;
			const body: string[] = [];
			const rightRows = ["", ...right, ""];
			if (twoColumns) {
				for (let row = 0; row < Math.max(left.length + 1, rightRows.length); row++) {
					body.push(edge("│") + pad(left[row] ?? "", leftWidth) + edge("│") + cell(rightRows[row] ?? "") + edge("│"));
				}
			} else {
				for (const line of left) body.push(edge("│") + pad(line, rightWidth) + edge("│"));
				for (const line of rightRows) body.push(edge("│") + cell(line) + edge("│"));
			}
			return ["", top, ...body, bottom, ""];
		};

		ctx.ui.setHeader((tui, theme) => {
			refresh = () => {
				cache = undefined;
				tui.requestRender();
			};
			return {
				invalidate() {
					cache = undefined;
				},
				render(width: number): string[] {
					if (width < 40) return [truncateToWidth(theme.fg("dim", `Pi v${VERSION}`), width)];
					if (cache?.width !== width) cache = { width, lines: build(theme, width) };
					return cache.lines;
				},
			};
		});
		// Some packages add their tools after the session starts.
		timer = setTimeout(() => refresh(), 2000);
	});

	pi.on("model_select", (event) => {
		model = event.model;
		refresh();
	});

	pi.on("session_shutdown", () => {
		clearTimeout(timer);
		refresh = () => {};
	});
}
