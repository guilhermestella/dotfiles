import { View, div } from "gpui-kit";
import { focused, keys, nextCommand, panes, run, terminals } from "herdr";

const MOD = "smart-splits-backend-herdr-app";

const COMMANDS = {
  "move-left": { action: "move", direction: "left" },
  "move-down": { action: "move", direction: "down" },
  "move-up": { action: "move", direction: "up" },
  "move-right": { action: "move", direction: "right" },
  "resize-left": { action: "resize", direction: "left" },
  "resize-down": { action: "resize", direction: "down" },
  "resize-up": { action: "resize", direction: "up" },
  "resize-right": { action: "resize", direction: "right" },
};

const getKeys = (command) =>
  keys().find((k) => k.action === `${MOD}.${command}`)?.keys;

const isNeovim = (focus) => {
  const program =
    terminals().find((t) => t.address === focus.terminal)?.program ||
    panes().find((p) => p.pane === focus.pane)?.program;

  const key = String(program?.key ?? "").toLowerCase();
  const name = String(program?.name ?? "").toLowerCase();
  return (
    ["nvim", "vim"].includes(key) ||
    ["neovim", "nvim", "vim", "gvim"].includes(name)
  );
};

export default class SmartSplitsBackend extends View {
  init(_props, cx) {
    cx.spawn(async (cx) => {
      for (;;) {
        const command = await nextCommand();
        if (Object.hasOwn(COMMANDS, command)) {
          await this.handle(command, cx);
        }
      }
    });
  }

  async handle(command, cx) {
    const { action, direction } = COMMANDS[command];
    const keys = getKeys(command);
    const focus = focused();

    if (isNeovim(focus)) {
      return run("terminal.send_key", { keys, terminal: focus.terminal });
    }

    switch (action) {
      case "move":
        return run("pane.go", { direction });
      case "resize":
        return run("pane.resize", { direction });
    }
  }

  render() {
    return div().id(MOD).w(0).h(0);
  }
}
