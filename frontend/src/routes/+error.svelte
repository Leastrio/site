<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import { page } from '$app/state';
</script>


<main class="relative max-w-2xl mx-auto py-8 px-4">
  <a href="/" class="relative inline-flex items-center gap-2 text-[#e88a8a] hover:text-[#de5959] font-bold mb-6">
    <span>&#8592;</span>
    <span class="relative">
      Go Back
      <RoughUnderline color="#e88a8a"/>
    </span>
  </a>

  <RoughBox strokeColor="#e88a8a" className="mt-8">
    <div class="bg-[#ffe8e8] px-6 py-8 text-center">
      <h1 class="text-3xl font-bold text-[#2d2d2d]">
        {page.status}
      </h1>
      <p class="mt-2 text-[#5d4e37]">
        {page.error.message}
      </p>
    </div>
  </RoughBox>
</main>
