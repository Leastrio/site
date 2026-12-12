<script>
  import rough from "roughjs";
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import TagChip from "$lib/components/tag_chip.svelte"
  import { tag_style } from "$lib/tags.js";
  import { Marked } from "marked";
  import { markedHighlight } from "marked-highlight";
  import hljs from "highlight.js/lib/core";
  import { focus, toggle_focus } from "$lib/focus.svelte.js";
  import Toc from "$lib/components/toc.svelte";
  import Keymap from "$lib/components/blog/keymap.svelte";
  import Bytes from "$lib/components/blog/bytes.svelte";
  import { mount, unmount } from "svelte";


  import elixir from "highlight.js/lib/languages/elixir";
  import nix from "highlight.js/lib/languages/nix";
  import bash from "highlight.js/lib/languages/bash";
  import shell from "highlight.js/lib/languages/shell";
  import rust from "highlight.js/lib/languages/rust";
  import javascript from "highlight.js/lib/languages/javascript";
  import typescript from "highlight.js/lib/languages/typescript";
  import json from "highlight.js/lib/languages/json";
  import c from "highlight.js/lib/languages/c";
  import python from "highlight.js/lib/languages/python";
  import css from "highlight.js/lib/languages/css";
  import xml from "highlight.js/lib/languages/xml";
  import ini from "highlight.js/lib/languages/ini";
  import yaml from "highlight.js/lib/languages/yaml";
  import diff from "highlight.js/lib/languages/diff";
  import plaintext from "highlight.js/lib/languages/plaintext";

  hljs.registerLanguage("elixir", elixir);
  hljs.registerLanguage("nix", nix);
  hljs.registerLanguage("bash", bash);
  hljs.registerLanguage("shell", shell);
  hljs.registerLanguage("rust", rust);
  hljs.registerLanguage("javascript", javascript);
  hljs.registerLanguage("typescript", typescript);
  hljs.registerLanguage("json", json);
  hljs.registerLanguage("c", c);
  hljs.registerLanguage("python", python);
  hljs.registerLanguage("css", css);
  hljs.registerLanguage("xml", xml);
  hljs.registerLanguage("ini", ini);
  hljs.registerLanguage("yaml", yaml);
  hljs.registerLanguage("diff", diff);
  hljs.registerLanguage("plaintext", plaintext);

  let { data } = $props();

  const WIDGETS = { keymap: Keymap, bytes: Bytes };

  const esc = (s) =>
    s.replace(/[&<>"']/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[ch]);

  const CALLOUTS = {
    NOTE: { label: "✎ note", stroke: "#4a7c9b" },
    TIP: { label: "✦ tip", stroke: "#2d8a2d" },
    WARNING: { label: "⚠ warning", stroke: "#c46a2b" },
  };

  const marked = new Marked(
    markedHighlight({
      emptyLangClass: "hljs",
      langPrefix: "hljs language-",
      highlight(code, lang) {
        if (Object.hasOwn(WIDGETS, lang)) return code;
        const language = hljs.getLanguage(lang) ? lang : "plaintext";
        return hljs.highlight(code, { language }).value;
      },
    }),
    {
      renderer: {
        code({ text, lang }) {
          const [name = "", ...rest] = (lang ?? "").trim().split(/\s+/);
          if (Object.hasOwn(WIDGETS, name)) return `<div class="widget rough" data-stroke="#6b4e8d" data-widget="${name}" data-src="${esc(text)}"></div>`;
          const label = rest.join(" ") || name || "text";
          const language = hljs.getLanguage(name) ? name : "plaintext";
          return `<div class="code-block rough" data-stroke="#2d2d2d"><span class="code-tab">${esc(label)}</span><button type="button" class="copy-btn">copy</button><pre><code class="hljs language-${esc(language)}">${text}</code></pre></div>`;
        },
        blockquote({ text, tokens }) {
          const match = /^\s*\[!(NOTE|TIP|WARNING)\][ \t]*\n?/i.exec(text);
          if (!match) return `<blockquote>${this.parser.parse(tokens)}</blockquote>`;
          const kind = match[1].toUpperCase();
          const callout = CALLOUTS[kind];
          const body = this.parser.parse(marked.lexer(text.slice(match[0].length)));
          return `<div class="callout callout-${kind.toLowerCase()} rough" data-stroke="${callout.stroke}"><span class="callout-tape" aria-hidden="true"></span><span class="callout-label">${callout.label}</span>${body}</div>`;
        },
        heading({ tokens, depth, text }) {
          const id = text.toLowerCase().replace(/<[^>]+>/g, "").replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
          return `<h${depth} id="${id}">${this.parser.parseInline(tokens)}</h${depth}>`;
        },
      },
    }
  );

  const found = $derived("content" in data.post);
  const html = $derived(found ? marked.parse(data.post.content) : "");
  const theme = $derived(
    found && data.post.tags.length ? tag_style(data.post.tags[0]) : { bg: "#e8d4f0", text: "#4a3066", stroke: "#6b4e8d" }
  );

  const date_fmt = $derived(
    found
      ? new Date(data.post.date).toLocaleDateString(undefined, { year: "numeric", month: "long", day: "numeric" })
      : ""
  );

  const reading_time = $derived(
    found ? Math.max(1, Math.ceil(data.post.content.trim().split(/\s+/).length / 225)) : 0
  );

  let article = $state();

  function edge(el) {
    el.querySelector(":scope > svg.rough-edge")?.remove();
    const w = el.offsetWidth;
    const h = el.offsetHeight;
    if (!w || !h) return;
    const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
    svg.setAttribute("class", "rough-edge");
    svg.setAttribute("aria-hidden", "true");
    el.appendChild(svg);
    svg.appendChild(
      rough.svg(svg).rectangle(2, 2, w - 4, h - 4, {
        stroke: el.dataset.stroke,
        strokeWidth: 2,
        roughness: 1.4,
        bowing: 1,
      })
    );
  }

  $effect(() => {
    void html;
    if (!article) return;
    const widgets = [...article.querySelectorAll(".widget")].map((target) =>
      mount(WIDGETS[target.dataset.widget], { target, props: { source: target.dataset.src } })
    );
    const draw = () => article.querySelectorAll(".rough").forEach(edge);
    draw();
    const observer = new ResizeObserver(draw);
    observer.observe(article);
    article.addEventListener("click", on_click);
    return () => {
      observer.disconnect();
      article.removeEventListener("click", on_click);
      widgets.forEach((widget) => unmount(widget));
    };
  });

  function on_click(event) {
    const button = event.target.closest(".copy-btn");
    if (!button) return;
    const code = button.parentElement.querySelector("pre")?.textContent ?? "";
    navigator.clipboard.writeText(code).then(
      () => {
        button.textContent = "copied!";
        button.classList.add("copied");
        setTimeout(() => {
          button.textContent = "copy";
          button.classList.remove("copied");
        }, 1300);
      },
      () => {}
    );
  }
</script>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <div class="mb-6 flex items-center justify-between gap-4">
    <a href="/blog" class="relative inline-flex items-center gap-2 text-[#6b4e8d] hover:text-[#4a3066] night:text-[#d4b8e8] night:hover:text-white font-bold">
      <span>&#8592;</span>
      <span class="relative">all posts<RoughUnderline color="#6b4e8d" /></span>
    </a>
    <button
      type="button"
      onclick={toggle_focus}
      aria-pressed={focus.on}
      class="font-mono text-xs font-bold text-[#7a6a55] hover:text-[#2d2d2d] night:text-[#a898c8] night:hover:text-white"
    >
      {focus.on ? "☀ exit focus" : "☾ focus mode"}
    </button>
  </div>

  {#if found}
    <Toc target={article} {html} />
    <div class="reading-column relative z-10">
      <header
        class="mb-10"
        style:view-transition-name={`post-${data.post.slug}`}
        style="--accent: {theme.stroke}; --accent-bg: {theme.bg}"
      >
        <div class="mb-4 flex flex-wrap items-center justify-center gap-x-3 gap-y-2">
          <span class="font-mono text-xs text-[#7a6a55] night:text-[#c4b4dc]">{date_fmt} · {reading_time} min read</span>
          {#each data.post.tags as tag}
            <TagChip {tag} />
          {/each}
        </div>
        <h1
          class="text-center text-4xl md:text-5xl font-black leading-[1.05] tracking-tight [text-wrap:balance] text-[#2d2d2d] night:text-[#fff0f6] [text-shadow:3px_3px_0_var(--accent-bg)] night:[text-shadow:3px_3px_0_var(--accent),6px_6px_0_#000]"
          style:view-transition-name={`post-title-${data.post.slug}`}
        >
          {data.post.title}
        </h1>
      </header>

      <article
        bind:this={article}
        class="post-body prose max-w-none text-[17px] leading-[1.75] prose-headings:font-black prose-headings:tracking-tight prose-headings:text-[#2d2d2d] prose-p:text-[#3d3d3d] prose-a:text-[#6b4e8d] prose-a:font-semibold prose-a:no-underline prose-a:hover:underline prose-code:text-[#6b4e8d] prose-code:bg-[#f0e8f5] prose-code:px-1 prose-code:py-0.5 prose-code:rounded prose-code:before:content-none prose-code:after:content-none prose-strong:text-[#2d2d2d] prose-ul:text-[#3d3d3d] prose-ol:text-[#3d3d3d] prose-li:text-[#3d3d3d] night:prose-headings:text-[#f0e6ff] night:prose-p:text-[#d8cce8] night:prose-strong:text-[#f0e6ff] night:prose-ul:text-[#d8cce8] night:prose-ol:text-[#d8cce8] night:prose-li:text-[#d8cce8] night:prose-a:text-[#d4b8e8] night:prose-code:bg-[#2e2440] night:prose-code:text-[#e8d4f0]"
      >
        {@html html}
      </article>

      <footer class="mt-12 flex flex-wrap items-center justify-between gap-4 border-t-2 border-dashed border-[#e4d8c8] night:border-[#3a3048] pt-6 font-mono text-sm">
        <a href="/blog" class="relative font-bold text-[#6b4e8d] hover:text-[#4a3066] night:text-[#d4b8e8] night:hover:text-white">
          ← all posts
          <RoughUnderline color="#6b4e8d" />
        </a>
        <button
          type="button"
          onclick={() => window.scrollTo({ top: 0, behavior: "smooth" })}
          class="font-bold text-[#7a6a55] hover:text-[#2d2d2d] night:text-[#a898c8] night:hover:text-white"
        >
          back to top ↑
        </button>
      </footer>
    </div>
  {:else}
    <RoughBox strokeColor="#e88a8a" className="mt-8">
      <div class="bg-[#ffe8e8] night:bg-[#3a2224] px-6 py-8 text-center">
        <h1 class="text-3xl font-bold text-[#2d2d2d] night:text-[#ffd6d6]">
          Post not found
        </h1>
        <p class="mt-2 text-[#5d4e37] night:text-[#e8c4c4]">
          The blog post you are looking for doesnt exist
        </p>
      </div>
    </RoughBox>
  {/if}
</main>

<style>
  .post-body :global(.rough) { position: relative; }
  .post-body :global(img) {
    border: 2px solid #2d2d2d;
    border-radius: 14px 5px 12px 6px / 6px 12px 5px 14px;
    box-shadow: 4px 4px 0 var(--img-shadow, #e8d4f0);
  }
  :global(.night) .post-body :global(img) { --img-shadow: #3a2e4a; }
  .post-body :global(.rough-edge) {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    overflow: visible;
    pointer-events: none;
    z-index: 2;
  }

  .post-body :global(.code-block) { margin: 1.9em 0 1.6em; }
  .post-body :global(.code-block pre) {
    margin: 0;
    border: 0;
    border-radius: 0;
    background: #2a2238;
    color: #e8e0f0;
    padding: 1.5em 1.1em 1em;
    font-size: 0.85em;
    line-height: 1.65;
    overflow-x: auto;
  }
  .post-body :global(.code-block pre code) {
    background: none;
    color: inherit;
    padding: 0;
  }
  .post-body :global(.widget) { margin: 1.9em 0 1.6em; }
  .post-body :global(.code-tab) {
    position: absolute;
    top: -0.85em;
    left: 0.8em;
    z-index: 3;
    background: #2d2d2d;
    color: #ffe8b8;
    font: 11px/1.7 ui-monospace, monospace;
    padding: 0 0.6em;
  }
  .post-body :global(.copy-btn) {
    position: absolute;
    top: 0.55em;
    right: 0.55em;
    z-index: 3;
    background: #fff5eb;
    color: #2d2d2d;
    border: 2px solid #2d2d2d;
    font: 11px ui-monospace, monospace;
    padding: 0.1em 0.55em;
    cursor: pointer;
  }
  .post-body :global(.copy-btn.copied) { background: #b8e6b8; }

  .post-body :global(.hljs-keyword),
  .post-body :global(.hljs-literal),
  .post-body :global(.hljs-selector-tag) { color: #c9a0f0; }
  .post-body :global(.hljs-string),
  .post-body :global(.hljs-regexp),
  .post-body :global(.hljs-addition) { color: #b8e6b8; }
  .post-body :global(.hljs-comment),
  .post-body :global(.hljs-quote) { color: #8a7f9e; font-style: italic; }
  .post-body :global(.hljs-number),
  .post-body :global(.hljs-deletion) { color: #ffb3a7; }
  .post-body :global(.hljs-title),
  .post-body :global(.hljs-section) { color: #8fd3ff; }
  .post-body :global(.hljs-attr),
  .post-body :global(.hljs-attribute),
  .post-body :global(.hljs-property),
  .post-body :global(.hljs-variable),
  .post-body :global(.hljs-template-variable) { color: #ffd23f; }
  .post-body :global(.hljs-built_in),
  .post-body :global(.hljs-type),
  .post-body :global(.hljs-symbol) { color: #ffd8b8; }
  .post-body :global(.hljs-meta) { color: #a8d4f0; }

  .post-body :global(.callout) {
    margin: 1.9em 0.4em;
    padding: 0.9em 1em 0.8em;
    font-size: 0.95em;
    line-height: 1.6;
  }
  .post-body :global(.callout p) { margin: 0.25em 0 0; color: inherit; }
  .post-body :global(.callout-label) {
    display: block;
    font: 700 11px ui-monospace, monospace;
  }
  .post-body :global(.callout-tape) {
    position: absolute;
    top: -9px;
    left: 50%;
    width: 56px;
    height: 16px;
    margin-left: -28px;
    background: rgb(255 255 255 / 0.6);
    border: 1px solid rgb(0 0 0 / 0.08);
    transform: rotate(-3deg);
    z-index: 3;
  }
  .post-body :global(.callout-note) { background: #cfe4f2; color: #24506e; transform: rotate(-1deg); }
  .post-body :global(.callout-tip) { background: #cdecc8; color: #1f5a1f; transform: rotate(0.8deg); }
  .post-body :global(.callout-warning) { background: #ffe2c4; color: #7a3d12; transform: rotate(-0.6deg); }

  :global(.night) .post-body :global(.callout-note) { background: #1c2c3a; color: #cfe0ee; }
  :global(.night) .post-body :global(.callout-tip) { background: #1e3324; color: #cdeccd; }
  :global(.night) .post-body :global(.callout-warning) { background: #3a2a1c; color: #ffe2c4; }
  :global(.night) .post-body :global(.callout-tape) { background: rgb(255 255 255 / 0.15); }

  .reading-column { --paper: rgb(255 245 235 / 0.88); }
  :global(.night) .reading-column { --paper: rgb(31 27 46 / 0.88); }
  .reading-column::before {
    content: "";
    position: absolute;
    inset: -32px -56px;
    z-index: -1;
    background: var(--paper);
    -webkit-mask-image:
      linear-gradient(to right, transparent, #000 56px, #000 calc(100% - 56px), transparent),
      linear-gradient(to bottom, transparent, #000 32px, #000 calc(100% - 32px), transparent);
    -webkit-mask-composite: source-in;
    mask-image:
      linear-gradient(to right, transparent, #000 56px, #000 calc(100% - 56px), transparent),
      linear-gradient(to bottom, transparent, #000 32px, #000 calc(100% - 32px), transparent);
    mask-composite: intersect;
  }

  @media (max-width: 640px) {
    .reading-column::before {
      inset: -24px -16px;
    }
  }
</style>
