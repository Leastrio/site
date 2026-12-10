export async function load({ fetch }) {
  const [posts, now] = await Promise.all([
    fetch("/api/posts").then((r) => r.json()),
    fetch("/api/now").then((r) => r.json()).catch(() => ({ track: null })),
  ]);

  return { posts, track: now.track };
}
