<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import * as d3 from 'd3';

  let { data } = $props();
  let width = 640;
  let height = 350;

  let container;

  $effect(() => {
    const svg = d3
      .select(container)
      .append("svg")
      .attr("width", "100%")
      .attr("height", "100%")
      .attr("viewBox", `0 0 ${width} ${height}`)
      .attr("cursor", "default")

    const R = 120
    const nodes = data.domains.map((d, i) => {
      const a = (2 * Math.PI * i) / data.domains.length - Math.PI / 2
      return { id: d, x: width / 2 + R * Math.cos(a), y: height / 2 + R * Math.sin(a) }
    })
    
    const links = nodes.map((node, idx) => ({
      source: node.id,
      target: nodes[(idx + 1) % nodes.length].id
    }))

    const simulation = d3.forceSimulation(nodes)
      .force("charge", d3.forceManyBody())
      .force("link", d3.forceLink(links).id(d => d.id).distance(80))
      .force("x", d3.forceX(width / 2))
      .force("y", d3.forceY(height / 2))
      .force("radial", d3.forceRadial(190, width/2, height/2))
      .on("tick", ticked)

    const link = svg.append("g")
      .attr("stroke", "#d4b8e8")
      .attr("stroke-opacity", 1)
      .attr("stroke-width", 1)
      .selectAll("line")
      .data(links)
      .enter()
      .append("line")

    const node = svg.append("g")
      .selectAll("g")
      .data(nodes)
      .enter()
      .append("g")
      .call(
        d3.drag()
          .on("start", drag_start)
          .on("drag", dragged)
          .on("end", drag_end)
      )

    node
      .append("circle")
      .attr("r", 10)
      .attr("fill", "#c8a8e8")
      .attr("stroke", "#6b4e8d")
      .attr("stroke-width", 2)
      .on("mouseover", mouse_over)
      .on("mouseout", mouse_out)
      .on("click", click)

    node
      .append("text")
      .attr("dx", 14)
      .attr("dy", 4)
      .text(d => d.id)
      .attr("fill", "#5d4e37")
      .style("font-size", "14px")
      .style("font-weight", "bold")

    function drag_start(e, d) {
      if (!e.active) simulation.alphaTarget(0.3).restart();
      svg.style("cursor", "grabbing")
      d.fx = d.x
      d.fy = d.y
    }

    function dragged(e, d) {
      d.fx = e.x
      d.fy = e.y
    }

    function drag_end(e, d) {
      if (!e.active) simulation.alphaTarget(0);
      svg.style("cursor", "grab")
      d.fx = null
      d.fy = null
    }

    function mouse_over(e, d) {
      d3.select(this).attr("fill", "#a888d8")
      svg.style("cursor", "pointer")
    }

    function mouse_out(e, d) {
      d3.select(this).attr("fill", "#c8a8e8")
      svg.style("cursor", "default")
    }

    function click(e, d) {
      window.open(`https://${d.id}`, "_blank")
    }

    function ticked() {
      node.attr("transform", d => `translate(${d.x}, ${d.y})`)

      link
        .attr("x1", d => d.source.x)
        .attr("y1", d => d.source.y)
        .attr("x2", d => d.target.x)
        .attr("y2", d => d.target.y)
    }

    return () => {
      simulation.stop();
      d3.select(container).selectAll("*").remove();
    };
 }) 
</script>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <a href="/" class="relative inline-flex items-center gap-2 text-[#6b4e8d] hover:text-[#4a3066] font-bold mb-6">
    <span>&#8592;</span>
    <span class="relative">
      Go Back
      <RoughUnderline color="#6b4e8d"/>
    </span>
  </a>

  <RoughBox className="mb-6" strokeColor="#6b4e8d" strokeWidth={3} roughness={2}>
    <div class="bg-[#2d2d2d] py-4 px-6">
      <h1 class="text-3xl md:text-4xl font-black tracking-tight text-[#d4b8e8] text-shadow-[3px_3px_0_#a888d8,5px_5px_0_#2d2d2d]">
        my fun webring
      </h1>
    </div>
  </RoughBox>

  <RoughBox className="mb-8" strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#e8d4f0]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h2 class="text-xl font-bold text-[#d4b8e8]">
          :: Domains Currently Joined ::
        </h2>
      </div>
      <div class="p-5">
        <ol class="space-y-2 list-decimal list-inside">
          {#each data.domains as domain}
            <li class="text-[#5d4e37] font-bold">
              <span class="text-[#6b4e8d]">{domain}</span>
            </li>
          {/each}
        </ol>
      </div>
    </div>
  </RoughBox>

  <RoughBox strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[repeating-linear-gradient(45deg,#f8f0ff,#f8f0ff_10px,#f0e8f5_10px,#f0e8f5_20px)]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h3 class="text-xl font-bold text-[#d4b8e8]">:: Interactive Ring ::</h3>
      </div>
      <div class="p-4">
        <RoughBox strokeColor="#8b7ba8" roughness={1.2}>
          <div bind:this={container} class="bg-white w-full h-[350px]"></div>
        </RoughBox>
        <p class="text-sm text-[#8b7ba8] mt-3 text-center italic">drag the nodes around and click to visit!</p>
      </div>
    </div>
  </RoughBox>
</main>