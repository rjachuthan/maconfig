import { layout, run } from "herdr";

const ID = "sidebar";
export const DEFAULT_SIDEBAR_WIDTH = 300;

function findNode(node, id) {
  if (node?.id === id) return node;
  for (const child of node?.children ?? []) {
    const found = findNode(child, id);
    if (found) return found;
  }
  return null;
}

export const sidebarWidth = () => findNode(layout(), ID)?.size?.px ?? DEFAULT_SIDEBAR_WIDTH;
// The same as Cmd+B (keys.json): shown in full, or hidden.
export const toggleSidebar = () => run("layout.toggle", { id: ID });
