<script>
	import './layout.css';

	let { children } = $props();
</script>

<div class="min-h-screen bg-[#fff5eb]">
  {@render children()}
</div>
