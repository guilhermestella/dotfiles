// smart-splits-backend-herdr: a herdr-app mod for smart-splits.nvim pane navigation.
//
// Bind in keys.json (note the dot, and the "terminal" section):
//   "terminal": {
//     "ctrl-h": "smart-splits-backend-herdr.left",
//     "ctrl-j": "smart-splits-backend-herdr.down",
//     "ctrl-k": "smart-splits-backend-herdr.up",
//     "ctrl-l": "smart-splits-backend-herdr.right"
//   }
//
// On each keypress:
//   1. If the focused terminal runs Neovim/Vim, send the key to it.
//   2. Otherwise move focus to the neighboring pane.
//   3. If focus did not move, send the key back to the original terminal.
//
// mod.json: { "place": "none" }. The mod only receives keys while the shown
// layout contains it, e.g.:
//   { "id": "smart-splits", "type": "block",
//     "content": { "mod": "smart-splits-backend-herdr" }, "size": { "px": 0 } }
//
// Crossing from a Neovim edge split into a Herdr pane is not handled here.
import { View, div } from "gpui-kit";
import { run, focused, panes, terminals, nextCommand } from "herdr";

const KEY_FOR_DIRECTION = {
  left: "ctrl-h",
  down: "ctrl-j",
  up: "ctrl-k",
  right: "ctrl-l",
};

// run() applies after it returns, so wait briefly before reading focus again.
const SETTLE_MS = 16;

function isNeovimProgram(program) {
  const key = String(program?.key ?? "").toLowerCase();
  const name = String(program?.name ?? "").toLowerCase();
  return ["nvim", "vim"].includes(key) || ["neovim", "nvim", "vim", "gvim"].includes(name);
}

// Look up the terminal itself, so layout terminal blocks are covered too.
function focusedProgram(focus) {
  const terminal = terminals().find((t) => t.address === focus.terminal);
  if (terminal?.program) return terminal.program;
  return panes().find((p) => p.pane === focus.pane)?.program;
}

function sendKey(key, terminal) {
  // Mod panes have no terminal.
  if (terminal) run("terminal.send_key", { keys: key, terminal });
}

export default class SmartSplitsBackend extends View {
  init(_props, cx) {
    cx.spawn(async (cx) => {
      for (;;) {
        const command = await nextCommand();
        if (Object.hasOwn(KEY_FOR_DIRECTION, command)) {
          await this.navigate(command, cx);
        }
      }
    });
  }

  async navigate(direction, cx) {
    const key = KEY_FOR_DIRECTION[direction];
    const focus = focused();
    if (!focus) return;

    // Neovim, or a layout terminal block (pane.go fails there).
    if (!focus.pane || isNeovimProgram(focusedProgram(focus))) {
      sendKey(key, focus.terminal);
      return;
    }

    run("pane.go", { direction });
    await new Promise((resolve) => cx.timer.after(SETTLE_MS, () => resolve()));

    if (focused()?.pane === focus.pane) {
      sendKey(key, focus.terminal);
    }
  }

  render() {
    return div().id("smart-splits-backend-herdr").w(0).h(0);
  }
}
