// @ts-nocheck
// pi-omp-theme 1.0.27 finds Pi from process.argv[1], but it does not follow
// symlinks. The npm "pi" command is a symlink on macOS, so the theme does not
// find Pi and does not show the message marks. This extension puts the real
// path in process.argv[1] before the theme does its check at session_start.
// Remove this file when the theme follows symlinks.
import { realpathSync } from "node:fs";

export default function () {
	try {
		process.argv[1] = realpathSync(process.argv[1]);
	} catch {
		// Keep the initial path if it is not possible to read it.
	}
}
