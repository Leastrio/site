<script>
  import { Picker } from "emoji-mart";
  import { onMount, createEventDispatcher, onDestroy } from "svelte";

  let emojiPickerEl;
  let picker;
  let mounted = false;

  const dispatch = createEventDispatcher();

  onMount(() => {
    picker = new Picker({
      theme: "light",
      autoFocus: true,
      onClickOutside: () => {
        if (mounted) dispatch("close");
      },
      onEmojiSelect: (emoji) => {
        dispatch("select", emoji);
      },
    });
    emojiPickerEl.appendChild(picker);
    setTimeout(() => {
      mounted = true;
    }, 1);
  });

  onDestroy(() => {
    picker = null;
    emojiPickerEl = null;
  });
</script>

<!-- svelte-ignore a11y_click_events_have_key_events -->
<div
  onclick={(e) => { e.preventDefault(); e.stopPropagation(); }}
  bind:this={emojiPickerEl}
  role="button"
  tabindex="0"
></div>
