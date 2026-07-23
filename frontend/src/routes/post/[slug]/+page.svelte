<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import { Marked } from "marked";
  import { markedHighlight } from "marked-highlight";
  import hljs from "highlight.js/lib/core";
  import "highlight.js/styles/vs.css";

  
  import elixir from "highlight.js/lib/languages/elixir";
  import plaintext from "highlight.js/lib/languages/plaintext"
  hljs.registerLanguage("elixir", elixir);
  hljs.registerLanguage("plaintext", plaintext);

  let { data } = $props();

  const marked = new Marked(
    markedHighlight({
      emptyLangClass: "hljs",
      langPrefix: "hljs language-",
      highlight(code, lang, info) {
        const language = hljs.getLanguage(lang) ? lang : 'plaintext';
        return hljs.highlight(code, { language }).value;
      }
    })
  );

  const date_fmt = $derived(
    new Date(data.post.date).toLocaleDateString(undefined, {
      year: "numeric",
      month: "long",
      day: "numeric"
    })
  );
  const tags_fmt = $derived(new Intl.ListFormat(undefined, {type: "unit"}).format(data.post.tags));
  
  const reading_time = $derived(
    Math.max(
      1,
      Math.ceil(
        (data.post.content.trim().split(/\s+/).length) / 225
      )
    )
  );
</script>


<main class="relative max-w-2xl mx-auto py-8 px-4">
  <a href="/" class="relative inline-flex items-center gap-2 text-[#1a5c1a] hover:text-[#0d2d0d] font-bold mb-6">
    <span>&#8592;</span>
    <span class="relative">
      Go Back
      <RoughUnderline color="#1a5c1a"/>
    </span>
  </a>

  {#if "content" in data.post}
    <RoughBox className="mb-6" strokeColor="#6b4e8d">
      <div class="bg-[#2d2d2d] px-6 py-4">
        <h1 class="text-3xl font-bold text-[#f8b4d9] text-shadow-[3px_3px_0_#6b4e8d]">
          {data.post.title}
        </h1>
      </div>
    </RoughBox>

    <RoughBox className="mb-8" strokeColor="#98d8aa">
      <div class="bg-[#e8f5e8] px-5 py-3">
        <p class="text-sm text-[#2d2d2d]">
          {date_fmt} • ~{reading_time} min read • Tags: 
          {#each data.post.tags as tag, i}
            <a class="relative text-[#1a5c1a] hover:text-[#0d2d0d]" href={`/tags/${tag}`}>{tag}</a>{i < data.post.tags.length - 1 ? ", " : ""}
          {/each}
        </p>
      </div>
    </RoughBox>

    <div class="flex items-center gap-3 my-8">
      <div class="flex-1 h-0.5 bg-[#d4d4d4]"></div>
      <span class="text-[#b8a08d]">✦</span>
      <div class="flex-1 h-0.5 bg-[#d4d4d4]"></div>
    </div>

    <RoughBox className="mb-8" strokeColor="#d4b8e8">
      <div class="bg-[#faf5ff] p-6">
        <article class="prose prose-headings:font-bold prose-headings:text-[#2d2d2d] prose-p:text-[#3d3d3d] prose-a:text-[#6b4e8d] prose-a:no-underline hover:prose-a:underline prose-pre:bg-[#f8f8f8] prose-pre:border prose-pre:border-[#e0e0e0] prose-code:text-[#6b4e8d] prose-code:bg-[#f5f0fa] prose-code:px-1 prose-code:py-0.5 prose-code:rounded prose-code:before:content-none prose-code:after:content-none prose-strong:text-[#2d2d2d] prose-ul:text-[#3d3d3d] prose-li:text-[#3d3d3d]">
          {@html marked.parse(data.post.content)}
        </article>
      </div>
    </RoughBox>
  {:else}
    <RoughBox strokeColor="#e88a8a" className="mt-8">
      <div class="bg-[#ffe8e8] px-6 py-8 text-center">
        <h1 class="text-3xl font-bold text-[#2d2d2d]">
          Post not found
        </h1>
        <p class="mt-2 text-[#5d4e37]">
          The blog post you are looking for doesnt exist
        </p>
      </div>
    </RoughBox>
  {/if}
</main>
