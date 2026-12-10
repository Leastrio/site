import { Socket } from "phoenix";

let socket;

export function visitor_id() {
  let id = localStorage.getItem("visitor_id");
  if (!id) {
    id = crypto.randomUUID();
    localStorage.setItem("visitor_id", id);
  }
  return id;
}

export function get_socket() {
  if (!socket) {
    socket = new Socket("/socket", { params: { visitor_id: visitor_id() } });
    socket.connect();
    document.addEventListener("visibilitychange", () => {
      if (document.hidden) socket.disconnect();
      else socket.connect();
    });
  }
  return socket;
}
