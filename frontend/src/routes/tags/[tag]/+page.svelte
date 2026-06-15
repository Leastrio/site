<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"

  let { data, params } = $props();
</script>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <a href="/" class="relative inline-flex items-center gap-2 text-[#1a5c1a] hover:text-[#0d2d0d] font-bold mb-6">
    <span>&#8592;</span>
    <span class="relative">
      Go Back
      <RoughUnderline color="#2d8a2d"/>
    </span>
  </a>

  <RoughBox className="mb-8" strokeColor="#2d8a2d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#b8e6b8]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h2 class="text-xl font-bold text-[#b8e6b8]">
          :: {params.tag} - {data.posts.length} post{data.posts.length > 1 ? "s" : ""} ::
        </h2>
      </div>
      <div class="p-5 space-y-3">
        {#each data.posts as post}
          <div class="flex items-center gap-2">
            <span class="text-[#2d8a2d]">&#9733;</span>
            <a class="relative text-[#1a5c1a] hover:text-[#0d2d0d] font-bold" href={`/post/${post.slug}`}>
              {post.date} — {post.title}
              <RoughUnderline color="#2d8a2d" />
            </a>
          </div>
        {/each}
      </div>
    </div>
  </RoughBox>
</main>
