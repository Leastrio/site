<script>
  import { box, btn, bad, copy_text } from "./style.js";

  let text = $state("");
  let error = $state("");
  let copied = $state(false);

  function run(indent) {
    error = "";
    try {
      text = JSON.stringify(JSON.parse(text), null, indent);
    } catch (err) {
      error = err.message;
    }
  }

  async function copy() {
    await copy_text(text);
    copied = true;
    setTimeout(() => (copied = false), 1200);
  }
</script>

<textarea bind:value={text} rows="14" class={box} placeholder="paste JSON"></textarea>
<div class="mt-2 flex flex-wrap gap-2">
  <button class={btn} onclick={() => run(2)}>pretty</button>
  <button class={btn} onclick={() => run(0)}>minify</button>
  <button class={btn} onclick={copy}>{copied ? "copied" : "copy"}</button>
</div>
{#if error}<p class={`mt-2 ${bad}`}>{error}</p>{/if}

