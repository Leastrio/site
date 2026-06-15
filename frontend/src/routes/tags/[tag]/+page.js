export const prerender = false;

export async function load({ fetch, params }) {
  const res = await fetch(`/api/tags/${params.tag}`);
  const posts = await res.json();

  return { posts };
}
