<script>
  import happy_cat from '$lib/assets/cat-happy.gif';
  import red_panda_flowers from '$lib/assets/red-panda-flowers.gif';

  let yes_btn;
  let no_btn;
  let rain_container;

  let image = red_panda_flowers;
  let text = "Will you be my Valentine Seraiah?";
  let show_buttons = true;
  let escaped = false;

  function create_emoji() {
    const emoji = document.createElement("div");
    emoji.className = "absolute text-lg animate-fall"
    emoji.textContent = "❤️";

    emoji.style.left = Math.random() * 100 + "vw";
    const duration = Math.random() * 3 + 2;
    emoji.style.animationDuration = duration + "s";

    rain_container.appendChild(emoji);
    setTimeout(() => {
      emoji.remove()
    }, duration * 1000);
  }

  function yes_click() {
    image = happy_cat;
    text = "yippie!!!!! 💖💐";
    show_buttons = false;
    document.body.classList.add("overflow-hidden")
    setInterval(create_emoji, 200)
  }

  function no_click() {
    if (!escaped) {
      const rect = no_btn.getBoundingClientRect();

      const placeholder = document.createElement("div");
      placeholder.style.width = rect.width + "px";
      placeholder.style.height = rect.height + "px";
      no_btn.parentNode.insertBefore(placeholder, no_btn);

      no_btn.style.transition = "none";
      no_btn.style.position = "fixed";
      no_btn.style.left = rect.left + "px";
      no_btn.style.top = rect.top + "px";
      void no_btn.offsetWidth;
      no_btn.style.transition = "";
      escaped = true;
    }

    const random_x = Math.random() * (window.innerWidth - no_btn.offsetWidth);
    const random_y = Math.random() * (window.innerHeight - no_btn.offsetHeight);

    no_btn.style.left = random_x + "px";
    no_btn.style.top = random_y + "px";
  }
</script>
<div bind:this={rain_container} class="pointer-events-none fixed inset-0 z-0"></div>
<div class="min-h-screen bg-pink-100 h-screen flex justify-center items-center">
  <div class="flex flex-col gap-y-6">
    <img id="image" class="h-auto w-3xs mx-auto" src={image} alt="valentine gif">
    <p id="text" class="text-2xl font-semibold text-center">{text}</p>
    {#if show_buttons}
      <div class="mx-auto flex gap-4 justify-center">
        <button bind:this={yes_btn} onclick={yes_click} class="z-10 rounded-full bg-green-600 px-4 py-2 text-white text-xl" type="button">Yes ❤️</button> 
        <button bind:this={no_btn} onclick={no_click} class="z-0 top-0 left-0 transition-all duration-200 rounded-full bg-red-600 px-4 py-2 text-white text-xl" type="button">No 😢</button>
      </div>
    {/if}
  </div>
</div>
