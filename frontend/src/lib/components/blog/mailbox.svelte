<script>
  import { untrack } from "svelte";
  import { fly } from "svelte/transition";

  let { source = "" } = $props();

  const speed = Number(untrack(() => source).match(/speed:\s*(\d+)/)?.[1]) || 1000;
  const still = typeof window !== "undefined" && window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;

  const LOOP = [
    "loop(Count) ->",
    "    receive",
    "        increment ->",
    "            loop(Count + 1);",
    "        {get, From} ->",
    "            From ! {count, Count},",
    "            loop(Count)",
    "    end.",
  ];

  let queue = $state([]);
  let count = $state(0);
  let paused = $state(false);
  let current = $state(null);
  let replies = $state([]);
  let note = $state("Waiting in receive for a message.");
  let nextId = 0;

  const lit = $derived(current === "increment" ? [2, 3] : current === "get" ? [4, 5, 6] : [1]);

  function send(...kinds) {
    for (const kind of kinds) queue.push({ id: nextId++, kind });
    if (paused) note = waitingNote();
  }

  function waitingNote() {
    const n = queue.length;
    return n
      ? `Paused. ${n} message${n === 1 ? "" : "s"} waiting. Sending never made you wait.`
      : "Paused. Messages you send will wait in the mailbox.";
  }

  function step() {
    if (paused) {
      current = null;
      note = waitingNote();
      return;
    }
    const message = queue.shift();
    if (!message) {
      current = null;
      note = "Waiting in receive for a message.";
      return;
    }
    current = message.kind;
    if (message.kind === "increment") {
      count += 1;
      note = `Took increment, looped again with Count = ${count}.`;
    } else {
      replies = [count, ...replies].slice(0, 6);
      note = `Took {get, From}, sent back {count, ${count}}, kept the same Count.`;
    }
  }

  function togglePause() {
    paused = !paused;
    step();
  }

  $effect(() => {
    const timer = setInterval(step, speed);
    return () => clearInterval(timer);
  });

  const button =
    "min-h-11 cursor-pointer rounded-[7px] border-2 border-[#2d2d2d] bg-[#fff5eb] px-3 py-2 text-[13px] font-bold text-[#2d2d2d] hover:bg-[#fbe1e5] focus-visible:outline-3 focus-visible:outline-offset-2 focus-visible:outline-[#b3243c] aria-pressed:border-[#b3243c] aria-pressed:bg-[#b3243c] aria-pressed:text-[#fff5eb] night:border-[#e8e0f0] night:bg-[#2a2238] night:text-[#e8e0f0] night:hover:bg-[#45202c] night:focus-visible:outline-[#ff9aaa] night:aria-pressed:border-[#ff9aaa] night:aria-pressed:bg-[#ff9aaa] night:aria-pressed:text-[#2a2238]";
  const label = "mb-1 text-xs font-bold text-[#7a6a55] night:text-[#a898c8]";
  const muted = "text-[#7a6a55] night:text-[#a898c8]";
</script>

<div class="not-prose p-4 font-mono text-[#2d2d2d] night:text-[#e8e0f0]">
  <div class="flex flex-wrap gap-2">
    <button type="button" class={button} onclick={() => send("increment")}>send increment</button>
    <button type="button" class={button} onclick={() => send("get")}>send {"{get, self()}"}</button>
    <button type="button" class={button} onclick={() => send("increment", "increment", "increment", "increment", "get")}>send 5 at once</button>
    <button type="button" class={button} aria-pressed={paused} onclick={togglePause}>{paused ? "resume actor" : "pause actor"}</button>
  </div>

  <div class="my-4 grid grid-cols-1 items-center gap-3 sm:grid-cols-[2.2fr_1.1fr]">
    <div class="min-w-0">
      <p class={label}>mailbox, oldest on the left</p>
      <div class="flex min-h-[58px] items-center gap-1.5 overflow-x-auto rounded-[10px] border-2 border-dashed border-[#b9ad9c] p-2 night:border-[#5d5272]" aria-live="polite">
        {#each queue as message (message.id)}
          <span
            in:fly={{ x: 24, duration: still ? 0 : 350 }}
            class={`flex-none rounded-[5px] border-2 border-[#2d2d2d] px-2 py-1.5 text-xs font-bold whitespace-nowrap night:border-[#e8e0f0] ${message.kind === "get" ? "bg-[#ffe8b8] night:bg-[#5a4a1e]" : "bg-[#fff5eb] night:bg-[#2a2238]"}`}
          >
            {message.kind === "get" ? "{get, self()}" : "increment"}
          </span>
        {:else}
          <span class={`m-auto text-[13px] ${muted}`}>empty</span>
        {/each}
      </div>
    </div>

    <div
      class={`mx-auto flex aspect-square w-[min(130px,100%)] flex-col items-center justify-center rounded-full border-3 border-[#b3243c] bg-[#fbe1e5] transition-transform duration-200 motion-reduce:transition-none night:border-[#ff9aaa] night:bg-[#45202c] ${current ? "scale-106" : ""}`}
    >
      <b class="text-[34px] leading-none font-black text-[#b3243c] night:text-[#ff9aaa]">{count}</b>
      <span class={`text-xs ${muted}`}>Count</span>
    </div>

  </div>

  <div class="mt-2.5 grid grid-cols-1 gap-3.5 sm:grid-cols-[1.3fr_1fr]">
    <div class="min-w-0">
      <p class={label}>running now</p>
      <pre class="m-0 overflow-x-auto rounded-lg bg-[#28203a] px-1 py-2.5 text-[13.5px] leading-relaxed text-[#f3e9ff]">{#each LOOP as line, i}<div class={`border-l-3 px-2.5 whitespace-pre ${lit.includes(i) ? "border-[#ff9aaa] bg-[#4a3a66]" : "border-transparent"}`}>{line}</div>{/each}</pre>
    </div>
    <div>
      <p class={label}>replies you got back</p>
      <ul class="m-0 list-none p-0 text-[13px] leading-[1.7]">
        {#each replies as reply, i}
          <li class={i > 0 ? muted : ""}>{`{count, ${reply}}`}</li>
        {:else}
          <li class={muted}>nothing yet</li>
        {/each}
      </ul>
    </div>
  </div>

  <p class={`mt-2.5 min-h-[1.5em] text-[13px] leading-normal ${muted}`}>{note}</p>
</div>

