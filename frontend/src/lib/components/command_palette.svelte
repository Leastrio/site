<script>
  import { goto } from "$app/navigation";
  import { tick } from "svelte";
  import RoughBox from "$lib/components/rough_box.svelte";

  const GROUPS = {
    links: { title: "links", icon: "★", color: "#2d8a2d", bg: "#b8e6b8", night_bg: "#1e3324" },
    projects: { title: "projects", icon: "◆", color: "#4a7c9b", bg: "#b8d4e8", night_bg: "#1c2c3a" },
    posts: { title: "blog posts", icon: "✎", color: "#6b4e8d", bg: "#e8d4f0", night_bg: "#2e2440" },
    actions: { title: "do something", icon: "✦", color: "#C24B78", bg: "#e0a3ba", night_bg: "#3a2230" },
  };

  const LINKS = [
    { label: "Home", href: "/" },
    { label: "Blog", href: "/blog" },
    { label: "Tech", href: "/tech" },
    { label: "Site Internals", href: "/internals" },
    { label: "Web Ring Info", href: "/ring" },
    { label: "Github", href: "https://github.com/Leastrio/", external: true },
    { label: "RSS Feed", href: "/feed.xml", reload: true },
  ];

  const PROJECTS = [
    { label: "Encore", href: "https://encoreapp.fm", external: true },
    { label: "Beabadooble", href: "https://beabadooble.com/", external: true },
    { label: "Shaco", href: "https://github.com/Leastrio/Shaco", external: true },
    { label: "Dolos", href: "https://github.com/Leastrio/Dolos", external: true },
    {
      label: "Anti Ghost Ping",
      href: "https://discord.com/api/oauth2/authorize?client_id=699522828147490826&permissions=274878187648&scope=bot",
      external: true,
    },
  ];

  const ACTIONS = [
    { label: "Copy email", action: "copy_email" },
    { label: "Read a random post", action: "random_post" },
    { label: "Visit a random webring site", href: "/ring/leastr.io/rand", reload: true },
    { label: "View this site's source", href: "https://github.com/Leastrio/site", external: true },
  ];

  let open = $state(false);
  let query = $state("");
  let selected = $state(0);
  let posts = $state([]);
  let flash = $state(null);
  let loaded = false;
  let input = $state();
  let list = $state();

  const groups = $derived.by(() => {
    const all = [
      ["links", LINKS],
      ["projects", PROJECTS],
      ["posts", posts.map((p) => ({ label: p.title, href: `/post/${p.slug}`, tags: p.tags ?? [] }))],
      ["actions", posts.length ? ACTIONS : ACTIONS.filter((a) => a.action !== "random_post")],
    ];
    const q = query.trim().toLowerCase();
    return all
      .map(([key, items]) => ({
        key,
        items: q
          ? items
              .map((item) => ({ item, score: score(`${item.label} ${(item.tags ?? []).join(" ")}`.toLowerCase(), q) }))
              .filter((r) => r.score > 0)
              .sort((a, b) => b.score - a.score)
              .map((r) => r.item)
          : items,
      }))
      .filter((g) => g.items.length);
  });

  const flat = $derived(groups.flatMap((g) => g.items.map((item) => ({ ...item, group: g.key }))));

  function score(text, q) {
    if (text.startsWith(q)) return 3;
    if (text.split(/\s+/).some((w) => w.startsWith(q))) return 2.5;
    if (text.includes(q)) return 2;
    let i = 0;
    for (const ch of text) if (ch === q[i]) i++;
    return i === q.length ? 1 : 0;
  }

  function index_of(group, item) {
    return flat.findIndex((f) => f.group === group && f.label === item.label);
  }

  async function show() {
    open = true;
    query = "";
    selected = 0;
    flash = null;
    if (!loaded) {
      loaded = true;
      try {
        const res = await fetch("/api/posts");
        posts = (await res.json()).sort((a, b) => new Date(b.date) - new Date(a.date));
      } catch {
        loaded = false;
      }
    }
    await tick();
    input?.focus();
  }

  function hide() {
    open = false;
  }

  async function run(item) {
    if (!item) return;
    if (item.action === "copy_email") {
      try {
        await navigator.clipboard.writeText("jacob@leastr.io");
        flash = "copied jacob@leastr.io ♡";
      } catch {
        flash = "couldn't copy, it's jacob@leastr.io";
      }
      setTimeout(hide, 900);
      return;
    }
    hide();
    if (item.action === "random_post") {
      const p = posts[Math.floor(Math.random() * posts.length)];
      goto(`/post/${p.slug}`);
    } else if (item.external) {
      window.open(item.href, "_blank", "noopener");
    } else if (item.reload) {
      window.location.href = item.href;
    } else {
      goto(item.href);
    }
  }

  async function move(delta) {
    if (!flat.length) return;
    selected = (selected + delta + flat.length) % flat.length;
    await tick();
    list?.querySelector(`[data-i="${selected}"]`)?.scrollIntoView({ block: "nearest" });
  }

  function on_window_key(e) {
    if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k") {
      e.preventDefault();
      open ? hide() : show();
    }
  }

  function on_input_key(e) {
    if (e.key === "ArrowDown") {
      e.preventDefault();
      move(1);
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      move(-1);
    } else if (e.key === "Enter") {
      e.preventDefault();
      run(flat[selected]);
    } else if (e.key === "Escape") {
      hide();
    }
  }

  $effect(() => {
    void query;
    selected = 0;
  });
</script>

<svelte:window onkeydown={on_window_key} />

{#if open}
  <div
    class="fixed inset-0 z-50 flex items-start justify-center bg-[#2d2d2d]/40 night:bg-black/55 px-4 pt-[12vh]"
    onclick={(e) => e.target === e.currentTarget && hide()}
    onkeydown={(e) => e.key === "Escape" && hide()}
    role="presentation"
  >
    <div class="w-full max-w-xl">
      <RoughBox strokeColor="#6b4e8d" strokeWidth={3} roughness={1.8}>
        <div class="bg-[#f4eef8] night:bg-[#2a2340]" role="dialog" aria-modal="true" aria-label="search">
          <div class="flex items-center justify-between bg-[#2d2d2d] night:bg-[#15121e] px-5 py-3">
            <h2 class="text-2xl font-bold text-[#d4b8e8]">:: Search ::</h2>
            <button
              type="button"
              onclick={hide}
              class="rounded-sm bg-white px-2 font-mono text-xs font-bold leading-5 text-[#2d2d2d]"
            >
              esc
            </button>
          </div>

          <div class="p-4 pb-2">
            <input
              bind:this={input}
              bind:value={query}
              onkeydown={on_input_key}
              placeholder="pages, projects, posts, or do something..."
              aria-label="search pages, projects and posts"
              class="w-full border-2 border-[#7c6b96] bg-white night:bg-[#1f1a2a] px-4 py-2.5 text-lg font-bold text-[#2d2d2d] night:text-[#f0e6ff] placeholder:text-[#9a8fa8] outline-none focus:border-[#6b4e8d]"
            />
          </div>

          {#if flash}
            <p class="px-5 pb-6 pt-3 text-center text-lg font-bold text-[#C24B78] night:text-[#ff9ec7]">{flash}</p>
          {:else}
            <div bind:this={list} class="max-h-[22rem] overflow-y-auto px-4 pb-4" role="listbox">
              {#each groups as g (g.key)}
                {@const style = GROUPS[g.key]}
                <p class="px-4 pb-1 pt-3 font-mono text-sm text-[#7c6b96] night:text-[#a898c8]">{style.title}</p>
                {#each g.items as item (item.label)}
                  {@const i = index_of(g.key, item)}
                  {@const on = i === selected}
                  <button
                    type="button"
                    role="option"
                    aria-selected={on}
                    data-i={i}
                    onclick={() => run(item)}
                    onmousemove={() => (selected = i)}
                    style="--c: {style.color}; --bg: {style.bg}; --nbg: {style.night_bg}"
                    class={`flex w-full items-center gap-3 border-y-2 px-4 py-1.5 text-left text-xl font-bold text-[#2d2d2d] night:text-[#f0e6ff] ${
                      on ? "border-[var(--c)] bg-[var(--bg)] night:bg-[var(--nbg)]" : "border-transparent"
                    }`}
                  >
                    <span class="w-5 shrink-0 text-center text-[var(--c)]" aria-hidden="true">{style.icon}</span>
                    <span class="truncate">{item.label}</span>
                  </button>
                {/each}
              {/each}
              {#if !flat.length}
                <p class="px-4 py-8 text-center italic text-[#7c6b96] night:text-[#a898c8]">nothing matches that</p>
              {/if}
            </div>
          {/if}
        </div>
      </RoughBox>
    </div>
  </div>
{/if}
