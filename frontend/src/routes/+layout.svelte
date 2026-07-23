<script>
	import './layout.css';
  import Flowers from "$lib/components/flowers.svelte";

	let { children } = $props();
</script>

<div class="min-h-screen bg-[#fff5eb]">
  <Flowers />
  {@render children()}
</div>
