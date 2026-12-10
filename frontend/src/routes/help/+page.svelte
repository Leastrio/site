<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import QuickExit from "$lib/components/quick_exit.svelte";

  const emergency = [
    {
      name: "988 Suicide & Crisis Lifeline",
      detail: "Call or text 988, confidential crisis support in the U.S",
      href: "https://988lifeline.org/"
    },
    {
      name: "RAINN Sexual Assault Hotline",
      detail: "Call 800-656-HOPE, text HOPE to 64673, or use online chat",
      href: "https://rainn.org/resources"
    },
    {
      name: "National Domestic Violence Hotline",
      detail: "Call 800-799-SAFE, text START to 88788, or use online chat",
      href: "https://www.thehotline.org/get-help/"
    }
  ]

  const resources = [
    {
      title: "Mental health",
      color: "#b8d4e8",
      stroke: "#4a7c9b",
      text: "#2d5a7b",
      night_color: "#1c2c3a",
      night_text: "#b8d4e8",
      description:
        "Support for anxiety, depression, crisis, grief, loneliness, self-harm, and finding professional help",
      links: [
        {
          name: "988 Suicide & Crisis Lifeline",
          href: "https://988lifeline.org/"
        },
        {
          name: "NAMI Resource Center",
          href: "https://www.nami.org/resource-center/"
        },
        {
          name: "NAMI HelpLine",
          href: "https://www.nami.org/support-education/nami-helpline/"
        }
      ]
    },
    {
      title: "Sexual violence & consent",
      color: "#e0a3ba",
      stroke: "#C24B78",
      text: "#8f3156",
      night_color: "#3a2230",
      night_text: "#f0c4d4",
      description:
        "Support after sexual violence, information about consent, and ways to support someone who has experienced it",
      links: [
        {
          name: "RAINN",
          href: "https://rainn.org/"
        },
        {
          name: "RAINN: If You Were Assaulted",
          href: "https://rainn.org/articles/sexual-assault/"
        },
        {
          name: "RAINN: Consent",
          href: "https://rainn.org/articles/what-is-consent/"
        }
      ]
    },
    {
      title: "Relationships & abuse",
      color: "#b8e6b8",
      stroke: "#2d8a2d",
      text: "#1a5c1a",
      night_color: "#1e3324",
      night_text: "#b8e6b8",
      description:
        "Information about unhealthy relationships, coercion, emotional abuse, safety planning, and getting support",
      links: [
        {
          name: "National Domestic Violence Hotline",
          href: "https://www.thehotline.org/"
        },
        {
          name: "love is respect",
          href: "https://www.loveisrespect.org/"
        },
        {
          name: "Safety Planning",
          href: "https://www.thehotline.org/plan-for-safety/"
        }
      ]
    },
    {
      title: "LGBTQ+ support",
      color: "#e8d4f0",
      stroke: "#6b4e8d",
      text: "#5b3e78",
      night_color: "#2e2440",
      night_text: "#e0ccff",
      description:
        "Crisis support, community resources, and a place to start if you're questioning, coming out, or feeling alone",
      links: [
        {
          name: "The Trevor Project",
          href: "https://www.thetrevorproject.org/get-help/"
        },
        {
          name: "Trans Lifeline",
          href: "https://translifeline.org/hotline/"
        },
        {
          name: "Trevor Project Resources",
          href: "https://www.thetrevorproject.org/resources/"
        }
      ]
    }
  ]
</script>

<main class="relative max-w-lg mx-auto py-8 px-4">
  <QuickExit />
  <RoughBox
    className="mb-6"
    strokeColor="#5d4e37"
    strokeWidth={3}
    roughness={2}
  >
    <div class="bg-[#2d2d2d] night:bg-[#15121e] py-6 px-6">
      <h1 class="text-center text-4xl md:text-5xl font-black tracking-tight text-[#fff0f6] text-shadow-[3px_3px_0_#ff6cb3,6px_6px_0_#2d2d2d]">
        you're not alone
      </h1>
    </div>
  </RoughBox>

  <RoughBox
    className="mb-6"
    strokeColor="#7c6b96"
    roughness={1.5}
  >
    <div class="bg-[#f4eef8] night:bg-[#2a2340] p-6 md:p-7">
      <p class="leading-relaxed text-[#6b5b84] night:text-[#d4c4ec]">
        If you are struggling or just trying to help someone you care about,
        there are people and resources out there for help.
      </p>
      <p class="mt-4 leading-relaxed text-[#6b5b84] night:text-[#d4c4ec]">
        You don't have to know what to say. You don't need to know if what you're experiencing is "bad enough".
        And you dont have to figure it all out on your own.
      </p>
    </div>
  </RoughBox>

  <RoughBox
    className="mb-6"
    strokeColor="#9b3d5d"
    strokeWidth={3}
    roughness={1.8}
  >
    <div class="bg-[#ffd6e3] night:bg-[#3a2230]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#ffd6e3]">
          :: I need help right now ::
        </h2>
      </div>
      <div class="p-5 space-y-4">
        {#each emergency as resource}
          <a
            href={resource.href}
            target="_blank"
            rel="noreferrer"
            class="block rounded-sm bg-white/70 hover:bg-white night:bg-white/10 night:hover:bg-white/15 p-4 transition-transform duration-200 hover:-translate-y-1 hover:rotate-1"
          >
            <p class="font-bold text-[#7d2948] night:text-[#ffb3c8]">
              {resource.name}
            </p>
            <p class="mt-1 text-sm leading-relaxed text-[#75465a] night:text-[#e8c4d2]">
              {resource.detail}
            </p>
          </a>
        {/each}
        <p class="pt-1 text-sm font-bold text-[#7d2948] night:text-[#ffb3c8]">
          If you're in immediate danger, contact your local
          emergency services
        </p>
      </div>
    </div>
  </RoughBox>

  <div class="mb-6 grid gap-4">
    {#each resources as resource}
      <RoughBox
        strokeColor={resource.stroke}
        strokeWidth={2.5}
        roughness={1.8}
      >
        <div
          class="bg-(--c) night:bg-(--nc)"
          style={`--c:${resource.color}; --nc:${resource.night_color}; --t:${resource.text}; --nt:${resource.night_text};`}
        >
          <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4 flex items-center justify-between gap-3">
            <h2 class="text-xl font-bold" style={"color: " + resource.color}>
              :: {resource.title} ::
            </h2>
          </div>

          <div class="p-5">
            <p class="leading-relaxed text-(--t) night:text-(--nt)">
              {resource.description}
            </p>

            <div class="mt-4 space-y-3">
              {#each resource.links as link}
                <div class="flex items-start gap-2">
                  <span style={"color: " + resource.stroke}>
                    ✦
                  </span>
                  <a href={link.href} target="_blank" rel="noreferrer" class="relative font-bold transition-colors hover:opacity-70 text-(--t) night:text-(--nt)">
                    {link.name}
                    <RoughUnderline color={resource.stroke} />
                  </a>
                </div>
              {/each}
            </div>
          </div>
        </div>
      </RoughBox>
    {/each}
  </div>

  <RoughBox
    className="mb-6"
    strokeColor="#8b6914"
    strokeWidth={2.5}
    roughness={1.8}
  >
    <div class="bg-[#ffe8b8] night:bg-[#3a3020]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#ffe8b8]">
          :: someone I care about is struggling ::
        </h2>
      </div>
      <div class="p-5 space-y-4 text-[#6b4e18] night:text-[#ffe8b8]">
        <p class="leading-relaxed">
          You don't need to know exactly what to say. You don't need to
          fix them. Sometimes just being the person who stays is enough.
        </p>
        <div class="space-y-3">
          <p>
            <strong>Listen.</strong>
            Let them talk without immediately trying to solve the problem.
          </p>
          <p>
            <strong>Believe them.</strong>
            You don't need to investigate their story.
          </p>
          <p>
            <strong>Don't blame them.</strong>
            Especially after sexual violence or abuse.
          </p>
          <p>
            <strong>Ask what they need.</strong>
            Sometimes people want advice. Sometimes they just want someone
            to listen.
          </p>
          <p>
            <strong>Help them find support.</strong>
            You can sit beside someone while they call a hotline or make
            an appointment.
          </p>
          <p>
            <strong>Take care of yourself too.</strong>
            Supporting someone doesn't mean becoming their only source
            of support or forgetting about yourself.
          </p>
        </div>
      </div>
    </div>
  </RoughBox>

  <RoughBox
    className="mb-6"
    strokeColor="#4a7c9b"
    strokeWidth={2.5}
    roughness={1.8}
  >
    <div class="bg-[#b8d4e8] night:bg-[#1c2c3a]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#b8d4e8]">
          :: a reminder ::
        </h2>
      </div>
      <div class="p-6 text-center">
        <p class="text-2xl font-black text-[#2d5a7b] night:text-[#d4e6f4]">
          You don't have to know what to call it
          <br />
          before you ask for help.
        </p>
        <p class="mt-4 leading-relaxed text-[#416b87] night:text-[#a8c4d8]">
          You are allowed to get help even if you are unsure, if someone told you it wasn't a big deal, and if you don't know what will happen next.
        </p>
      </div>
    </div>
  </RoughBox>

  <RoughBox
    strokeColor="#C24B78"
    strokeWidth={2.5}
    roughness={1.8}
  >
    <div class="bg-[#f8dce7] night:bg-[#3a2230]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#f8dce7]">
          :: why does this exist? ::
        </h2>
      </div>
      <div class="p-5 leading-relaxed text-[#70344e] night:text-[#f0c4d4]">
        <p>Finding help shouldn't require knowing what to search for.</p>
        <p class="mt-4">
          Sometimes you don't know whether what you're experiencing is
          serious enough. Sometimes you need someone else. And Sometimes you just need to know that you aren't the only person who's felt this way.
        </p>
        <p class="mt-4">
          I don't have all the answers, and this page isn't a replacement
          for professional help. I just wanted there to be one more place
          on the internet that says:
        </p>
        <p class="mt-5 text-center text-2xl font-black text-[#8f3156] night:text-[#ffb3c8]">
          you matter.
          <br />
          it's okay to ask for help.
        </p>
      </div>
    </div>
  </RoughBox>

  <div class="mt-6 text-center text-xs leading-relaxed text-[#8f7a72] night:text-[#a89cb8]">
    <p>
      This page is a collection of resources, not professional medical,
      legal, or mental health advice. Resource availability can change,
      so please check each organization's website for the latest
      information.
    </p>
  </div>
</main>
