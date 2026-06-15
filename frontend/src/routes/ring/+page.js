export async function load({ fetch }) {
  const res = await fetch("/ring/domains");
  const domains = await res.json();

  return { domains };
}
