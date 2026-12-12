export const box =
  "w-full px-3 py-2 font-mono text-sm bg-white night:bg-[#15121e] text-[#4a3066] night:text-[#e8d4f0] placeholder:text-[#9a86ad] border-2 border-[#6b4e8d] night:border-[#b89ad6]";
export const btn = "px-3 py-1 font-mono text-sm bg-[#6b4e8d] text-white disabled:opacity-50";
export const quiet = "px-3 py-1 font-mono text-sm underline";
export const bad = "font-mono text-sm text-[#b9572e] night:text-[#ffb59a]";
export const out =
  "w-full overflow-x-auto whitespace-pre-wrap break-all p-3 font-mono text-sm bg-[#f4eef8] night:bg-[#15121e] border-2 border-[#6b4e8d] night:border-[#b89ad6]";

export async function copy_text(text) {
  await navigator.clipboard.writeText(text);
}

