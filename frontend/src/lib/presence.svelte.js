import { Presence } from "phoenix";
import { get_socket } from "$lib/socket.js";

export const presence = $state({ visitors: [], me: null, total: null });

let channel = null;
let current_path = location.pathname;

export function join_presence() {
  if (channel) return;

  channel = get_socket().channel("visitors:lobby", () => ({ path: current_path }));
  const tracker = new Presence(channel);

  tracker.onSync(() => {
    presence.visitors = tracker.list((id, { metas }) => ({
      id,
      paths: metas.map((m) => m.path),
    }));
  });
  channel.on("total", (data) => (presence.total = data.total));
  channel.join().receive("ok", (reply) => (presence.me = reply.me));
}

export function set_path(path) {
  if (path === current_path) return;
  current_path = path;
  channel?.push("navigate", { path });
}
