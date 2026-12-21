defmodule Leastrio.Blog do
  use GenServer

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def init(_) do
    {:ok, load_posts()}
  end

  def handle_call(:list_posts, _from, state) do
    posts =
      state
      |> Map.values()
      |> Enum.map(&Map.drop(&1, [:html]))

    {:reply, posts, state}
  end

  def handle_call({:get_post, slug}, _from, state) do
    {:reply, Map.get(state, slug), state}
  end

  defp load_posts() do
    :code.priv_dir(:leastrio)
    |> Path.join("posts")
    |> File.ls!()
    |> Enum.filter(&String.ends_with?(&1, ".md"))
    |> Enum.map(&parse_post/1)
    |> Map.new(fn post -> {post.slug, post} end)
  end

  defp parse_post(filename) do
    path =
      :code.priv_dir(:leastrio)
      |> Path.join("posts")
      |> Path.join(filename)

    {meta, body} = File.read!(path) |> parse_frontmatter()

    tags =
      meta["tags"]
      |> String.replace(["[", "]"], "")
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    %{
      title: meta["title"],
      slug: meta["slug"],
      date: meta["date"],
      tags: tags,
      summary: summarize(body),
      reading_time: reading_time(body),
      html: Leastrio.Blog.Markdown.to_html(body)
    }
  end

  defp reading_time(body) do
    words = body |> String.split() |> length()
    max(1, ceil(words / 225))
  end

  defp parse_frontmatter(content) do
    case String.split(content, "---", parts: 3) do
      ["", fm, body] -> {parse_options(fm), String.trim(body)}
      _ -> {%{}, content}
    end
  end

  defp parse_options(fm) do
    fm
    |> String.split("\n")
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.map(fn line ->
      [k, v] = String.split(line, ":", parts: 2)
      {String.trim(k), String.trim(v)}
    end)
    |> Map.new()
  end

  defp summarize(body) do
    body
    |> String.split(~r/\n\s*\n/)
    |> Enum.map(&String.trim/1)
    |> Enum.find("", fn chunk ->
      chunk != "" and not String.starts_with?(chunk, ["#", "```", "!", "<", "|", "- ", "* ", ">"])
    end)
    |> String.replace(~r/!\[[^\]]*\]\([^)]*\)/, "")
    |> String.replace(~r/\[([^\]]+)\]\([^)]*\)/, "\\1")
    |> String.replace(~r/[*_`]/, "")
    |> String.replace(~r/\s+/, " ")
    |> truncate(280)
  end

  defp truncate(text, max) do
    if String.length(text) <= max do
      text
    else
      text
      |> String.slice(0, max)
      |> String.replace(~r/\s+\S*$/, "")
      |> Kernel.<>("…")
    end
  end

  def list_posts(), do: GenServer.call(__MODULE__, :list_posts)
  def get_post(slug), do: GenServer.call(__MODULE__, {:get_post, slug})
end
