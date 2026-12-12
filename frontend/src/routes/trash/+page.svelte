<script>
  import RoughBox from "$lib/components/rough_box.svelte";

  let token = $state(localStorage.getItem("upload_token") ?? "");
  let typed = $state("");
  let dragging = $state(false);
  let uploads = $state([]);

  let checking = $state(false);
  let error = $state("");

  async function save_token(event) {
    event.preventDefault();
    const guess = typed.trim();
    checking = true;
    error = "";

    try {
      const res = await fetch("/api/upload/check", {
        method: "POST",
        headers: { Authorization: `Bearer ${guess}` },
      });
      if (res.ok) {
        token = guess;
        localStorage.setItem("upload_token", token);
        typed = "";
      } else {
        error = res.status === 429 ? "too many tries, wait a minute" : "wrong password";
      }
    } catch {
      error = "couldn't reach the server";
    } finally {
      checking = false;
    }
  }

  function forget_token() {
    token = "";
    localStorage.removeItem("upload_token");
  }

  const PARALLEL = 3;
  const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

  async function upload_all(files) {
    for (const file of files) {
      const item = { name: file.name, image: file.type.startsWith("image/"), status: "uploading", failed: false, url: "", copied: false };
      uploads.unshift(item);
      await upload_one(file, uploads[0]);
    }
  }

  async function api(path, body, item) {
    for (;;) {
      const res = await fetch(path, {
        method: "POST",
        headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
        body: JSON.stringify(body),
      });
      if (res.status === 429) {
        item.status = "waiting a minute (rate limit)";
        await sleep(Number(res.headers.get("retry-after") ?? 60) * 1000);
        item.status = "uploading";
        continue;
      }
      const data = await res.json().catch(() => ({}));
      if (res.status === 401) forget_token();
      if (!res.ok) throw new Error(data.error ?? `failed (${res.status})`);
      return data;
    }
  }

  async function put(url, body, headers = {}) {
    for (let attempt = 1; ; attempt++) {
      try {
        const res = await fetch(url, { method: "PUT", headers, body });
        if (!res.ok) throw new Error(`r2 answered ${res.status}`);
        return res.headers.get("etag");
      } catch (err) {
        if (attempt === 3) throw err;
        await sleep(2000 * attempt);
      }
    }
  }

  async function upload_one(file, item) {
    try {
      const type = file.type || "application/octet-stream";
      const plan = await api("/api/upload/start", { filename: file.name, size: file.size, type }, item);

      if (plan.put) {
        await put(plan.put, file, { "Content-Type": type });
      } else {
        const etags = [];
        let next = 0;
        let done = 0;

        const worker = async () => {
          while (next < plan.pieces.length) {
            const i = next++;
            const piece = file.slice(i * plan.piece_size, (i + 1) * plan.piece_size);
            etags[i] = await put(plan.pieces[i], piece);
            if (!etags[i]) throw new Error("can't read the ETag, check the bucket's CORS rule");
            item.status = `${Math.round((++done / plan.pieces.length) * 100)}%`;
          }
        };

        await Promise.all(Array.from({ length: PARALLEL }, worker));
        item.status = "joining pieces";
        await api("/api/upload/finish", { key: plan.key, upload_id: plan.upload_id, etags }, item);
      }

      item.url = plan.url;
      item.status = "done";
    } catch (err) {
      item.status = err.message;
      item.failed = true;
    }
  }

  function on_paste(event) {
    if (!token || tab !== "upload" || event.target.closest?.("input, textarea")) return;
    const pasted = [...(event.clipboardData?.files ?? [])];
    if (!pasted.length) return;

    event.preventDefault();
    const now = new Date();
    const stamp = new Date(now - now.getTimezoneOffset() * 60000).toISOString().slice(0, 19).replace(/[T:]/g, "-");
    upload_all(
      pasted.map((file) =>
        /^image\.\w+$/.test(file.name)
          ? new File([file], file.name.replace("image", `paste-${stamp}`), { type: file.type })
          : file,
      ),
    );
  }

  function on_drop(event) {
    event.preventDefault();
    dragging = false;
    upload_all([...event.dataTransfer.files]);
  }

  let tab = $state("upload");

  const TOOLS = {
    json: () => import("$lib/tools/json.svelte"),
    diff: () => import("$lib/tools/diff.svelte"),
    image: () => import("$lib/tools/image.svelte"),
    color: () => import("$lib/tools/color.svelte"),
  };
  let tool = $state("json");
  let files = $state([]);
  let filter = $state("");
  let listing = $state("");
  const IMAGE = /\.(jpe?g|png|gif|webp|avif|svg)$/i;
  let shown = $derived(files.filter((f) => f.key.toLowerCase().includes(filter.toLowerCase())));

  async function open_bucket() {
    tab = "bucket";
    listing = "loading";
    try {
      const res = await fetch("/api/upload/list", { headers: { Authorization: `Bearer ${token}` } });
      const data = await res.json().catch(() => ({}));
      if (res.status === 401) forget_token();
      if (!res.ok) throw new Error(data.error ?? `failed (${res.status})`);
      if (!Array.isArray(data.files)) throw new Error("the server sent a page instead of the file list, is the /upload/list route in router.ex?");
      files = data.files.map((f) => ({ ...f, copied: false, deleting: false }));
      listing = "";
    } catch (err) {
      listing = err.message;
    }
  }

  async function remove(file) {
    if (!confirm(`Delete ${file.key}? This can't be undone.`)) return;
    file.deleting = true;
    try {
      const res = await fetch("/api/upload/delete", {
        method: "POST",
        headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
        body: JSON.stringify({ key: file.key }),
      });
      const data = await res.json().catch(() => ({}));
      if (res.status === 401) forget_token();
      if (!res.ok) throw new Error(data.error ?? `failed (${res.status})`);
      files = files.filter((f) => f.key !== file.key);
    } catch (err) {
      file.deleting = false;
      alert(`Couldn't delete ${file.key}: ${err.message}`);
    }
  }

  let links = $state([]);
  let link_url = $state("");
  let link_name = $state("");
  let link_status = $state("");
  const short = (link) => `${location.origin}/s/${link.name}`;

  async function links_api(path, body) {
    const res = await fetch(path, {
      method: body ? "POST" : "GET",
      headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
      body: body && JSON.stringify(body),
    });
    const data = await res.json().catch(() => ({}));
    if (res.status === 401) forget_token();
    if (!res.ok) throw new Error(data.error ?? `failed (${res.status})`);
    return data;
  }

  async function open_links() {
    tab = "links";
    link_status = "loading";
    try {
      const data = await links_api("/api/links");
      if (!Array.isArray(data.links)) throw new Error("the server sent a page instead of your links, are the /links routes in router.ex?");
      links = data.links.map((l) => ({ ...l, copied: false }));
      link_status = "";
    } catch (err) {
      link_status = err.message;
    }
  }

  async function make_link(event) {
    event.preventDefault();
    link_status = "";
    try {
      const link = await links_api("/api/links", { url: link_url, name: link_name });
      links.unshift({ ...link, copied: false });
      link_url = "";
      link_name = "";
      await navigator.clipboard?.writeText(short(link)).catch(() => {});
      link_status = `made ${short(link)} and copied it`;
    } catch (err) {
      link_status = err.message;
    }
  }

  async function remove_link(link) {
    if (!confirm(`Delete /s/${link.name}? Anyone using it will get a 404.`)) return;
    try {
      await links_api("/api/links/delete", { name: link.name });
      links = links.filter((l) => l.name !== link.name);
    } catch (err) {
      alert(`Couldn't delete it: ${err.message}`);
    }
  }

  async function copy_short(link) {
    await navigator.clipboard.writeText(short(link));
    link.copied = true;
    setTimeout(() => (link.copied = false), 1200);
  }

  function human(bytes) {
    const units = ["B", "KB", "MB", "GB", "TB"];
    let i = 0;
    while (bytes >= 1024 && i < units.length - 1) {
      bytes /= 1024;
      i++;
    }
    return `${bytes.toFixed(i ? 1 : 0)} ${units[i]}`;
  }

  async function copy(item) {
    await navigator.clipboard.writeText(item.url);
    item.copied = true;
    setTimeout(() => (item.copied = false), 1200);
  }
</script>

<svelte:window onpaste={on_paste} />

<svelte:head>
  <meta name="robots" content="noindex" />
</svelte:head>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <RoughBox className="mb-6" strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#e8d4f0] night:bg-[#2e2440]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4 flex items-center justify-between">
        <h2 class="text-xl font-bold text-[#d4b8e8]">:: Trash ::</h2>
        {#if token}
          <div class="flex gap-3 text-xs font-mono text-[#d4b8e8]">
            <button class={tab === "upload" ? "font-bold" : "underline"} onclick={() => (tab = "upload")}>upload</button>
            <button class={tab === "bucket" ? "font-bold" : "underline"} onclick={open_bucket}>bucket</button>
            <button class={tab === "links" ? "font-bold" : "underline"} onclick={open_links}>links</button>
            <button class={tab === "tools" ? "font-bold" : "underline"} onclick={() => (tab = "tools")}>tools</button>
            <button class="underline" onclick={forget_token}>forget password</button>
          </div>
        {/if}
      </div>

      <div class="p-5 text-[#4a3066] night:text-[#e8d4f0]">
        {#if !token}
          <form class="flex gap-2" onsubmit={save_token}>
            <input
              type="password"
              bind:value={typed}
              placeholder="password"
              class="flex-1 px-3 py-2 font-mono bg-white night:bg-[#15121e] text-[#4a3066] night:text-[#e8d4f0] placeholder:text-[#9a86ad] border-2 border-[#6b4e8d] night:border-[#b89ad6]"
            />
            <button class="px-4 py-2 font-bold bg-[#6b4e8d] text-white" disabled={checking}>
              {checking ? "checking" : "unlock"}
            </button>
          </form>
          {#if error}
            <p class="mt-2 font-mono text-sm text-[#b9572e] night:text-[#ffb59a]">{error}</p>
          {/if}
        {:else if tab === "tools"}
          <div class="flex gap-3 mb-4 font-mono text-sm">
            {#each Object.keys(TOOLS) as name}
              <button class={tool === name ? "font-bold" : "underline"} onclick={() => (tool = name)}>{name}</button>
            {/each}
          </div>
          {#await TOOLS[tool]() then mod}
            <mod.default onupload={(file) => { tab = "upload"; upload_all([file]); }} />
          {/await}
        {:else if tab === "links"}
          <form class="flex flex-wrap gap-2" onsubmit={make_link}>
            <input bind:value={link_url} placeholder="https://long-link" class="flex-[3] min-w-48 px-3 py-2 font-mono bg-white night:bg-[#15121e] text-[#4a3066] night:text-[#e8d4f0] placeholder:text-[#9a86ad] border-2 border-[#6b4e8d] night:border-[#b89ad6]" />
            <input bind:value={link_name} placeholder="name (optional)" class="flex-1 min-w-32 px-3 py-2 font-mono bg-white night:bg-[#15121e] text-[#4a3066] night:text-[#e8d4f0] placeholder:text-[#9a86ad] border-2 border-[#6b4e8d] night:border-[#b89ad6]" />
            <button class="px-4 py-2 font-bold bg-[#6b4e8d] text-white">shorten</button>
          </form>

          {#if link_status}
            <p class={`mt-3 font-mono text-sm ${link_status.startsWith("made") || link_status === "loading" ? "" : "text-[#b9572e] night:text-[#ffb59a]"}`}>
              {link_status}
            </p>
          {/if}

          {#each links as link (link.name)}
            <div class="mt-3 flex items-center gap-3 font-mono text-sm">
              <div class="flex-1 min-w-0">
                <a href={short(link)} target="_blank" class="block truncate underline">/s/{link.name}</a>
                <span class="block truncate text-xs opacity-75">{link.clicks} clicks · {link.url}</span>
              </div>
              <button class="px-2 py-1 bg-[#6b4e8d] text-white" onclick={() => copy_short(link)}>
                {link.copied ? "copied" : "copy"}
              </button>
              <button class="px-2 py-1 bg-[#b9572e] text-white" onclick={() => remove_link(link)}>delete</button>
            </div>
          {/each}
        {:else if tab === "bucket"}
          <div class="flex gap-2 items-center">
            <input
              bind:value={filter}
              placeholder="filter by name"
              class="flex-1 px-3 py-2 font-mono bg-white night:bg-[#15121e] text-[#4a3066] night:text-[#e8d4f0] placeholder:text-[#9a86ad] border-2 border-[#6b4e8d] night:border-[#b89ad6]"
            />
            <button class="px-3 py-2 font-bold bg-[#6b4e8d] text-white" onclick={open_bucket}>refresh</button>
          </div>

          {#if listing === "loading"}
            <p class="mt-3 font-mono text-sm">loading the bucket</p>
          {:else if listing}
            <p class="mt-3 font-mono text-sm text-[#b9572e] night:text-[#ffb59a]">{listing}</p>
          {:else}
            <p class="mt-3 font-mono text-xs">
              {shown.length} files · {human(shown.reduce((sum, f) => sum + f.size, 0))}
            </p>
            {#each shown as file (file.key)}
              <div class="mt-3 flex items-center gap-3 font-mono text-sm">
                {#if IMAGE.test(file.key)}
                  <img src={file.url} alt="" loading="lazy" class="w-12 h-12 shrink-0 object-cover border-2 border-[#6b4e8d] night:border-[#b89ad6]" />
                {:else}
                  <span class="w-12 h-12 shrink-0 grid place-items-center text-xs border-2 border-[#6b4e8d] night:border-[#b89ad6]">
                    {file.key.split(".").pop().slice(0, 4)}
                  </span>
                {/if}
                <div class="flex-1 min-w-0">
                  <a href={file.url} target="_blank" class="block truncate underline">{file.key}</a>
                  <span class="text-xs opacity-75">{human(file.size)} · {new Date(file.modified).toLocaleDateString()}</span>
                </div>
                <button class="px-2 py-1 bg-[#6b4e8d] text-white" onclick={() => copy(file)}>
                  {file.copied ? "copied" : "copy"}
                </button>
                <button class="px-2 py-1 bg-[#b9572e] text-white" disabled={file.deleting} onclick={() => remove(file)}>
                  {file.deleting ? "deleting" : "delete"}
                </button>
              </div>
            {/each}
          {/if}
        {:else}
          <label
            class={`block p-10 text-center font-mono border-2 border-dashed border-[#6b4e8d] night:border-[#b89ad6] cursor-pointer ${dragging ? "bg-[#d9c6f5] night:bg-[#3c2a66]" : ""}`}
            ondragover={(e) => { e.preventDefault(); dragging = true; }}
            ondragleave={() => (dragging = false)}
            ondrop={on_drop}
          >
            drop files here, click to pick, or paste with Ctrl+V
            <input
              type="file"
              multiple
              class="hidden"
              onchange={(e) => { upload_all([...e.currentTarget.files]); e.currentTarget.value = ""; }}
            />
          </label>

          {#each uploads as item}
            <div class="mt-3 flex items-center gap-3 font-mono text-sm">
              {#if item.url}
                {#if item.image}
                  <img src={item.url} alt="" class="w-12 h-12 object-cover border-2 border-[#6b4e8d]" />
                {/if}
                <a href={item.url} target="_blank" class="flex-1 truncate underline">{item.url}</a>
                <button class="px-2 py-1 bg-[#6b4e8d] text-white" onclick={() => copy(item)}>
                  {item.copied ? "copied" : "copy"}
                </button>
              {:else}
                <span class="flex-1 truncate">{item.name}</span>
                <span class={item.failed ? "text-[#b9572e] night:text-[#ffb59a]" : ""}>{item.status}</span>
              {/if}
            </div>
          {/each}
        {/if}
      </div>
    </div>
  </RoughBox>
</main>
