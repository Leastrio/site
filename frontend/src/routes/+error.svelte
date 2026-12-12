<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import Raccoon404 from "$lib/components/raccoon_404.svelte"
  import { page } from '$app/state';
</script>


<main class="relative max-w-2xl mx-auto py-8 px-4">
  <a href="/" class="relative inline-flex items-center gap-2 text-[#e88a8a] hover:text-[#de5959] night:text-[#ffb3b3] night:hover:text-white font-bold mb-6">
    <span>&#8592;</span>
    <span class="relative">
      Go Back
      <RoughUnderline color="#e88a8a"/>
    </span>
  </a>

  <RoughBox strokeColor="#e88a8a" className="mt-8">
    <div class="bg-[#ffe8e8] night:bg-[#3a2224] px-6 py-8 text-center">
      {#if page.status === 404}
        <Raccoon404 />
      {/if}
      <h1 class="text-3xl font-bold text-[#2d2d2d] night:text-[#ffd6d6]">
        {page.status}
      </h1>
      <p class="mt-2 text-[#5d4e37] night:text-[#e8c4c4]">
        {#if page.status === 404}
          a raccoon dug for <code>{page.url.pathname}</code> and couldn't find it
        {:else}
          {page.error.message}
        {/if}
      </p>
    </div>
  </RoughBox>
</main>

