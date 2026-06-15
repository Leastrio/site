export const prerender = false;

export async function load({ fetch, params }) {
  const res = await fetch(`/api/posts/${params.slug}`);
  const post = await res.json();

  return { ...post };
}
