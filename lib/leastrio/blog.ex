defmodule Leastrio.Blog do
  use GenServer

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def init(_) do
    {:ok, load_posts()}
  end

  def handle_call(:list_posts, _from, state) do
    posts = state 
      |> Map.values()
      |> Enum.map(&Map.drop(&1, [:content]))
    {:reply, posts, state}
  end

  def handle_call({:get_post, slug}, _from, state) do
    {:reply, Map.get(state, slug), state}
  end

  def handle_call({:get_tag, tag}, _from, state) do
    posts = state 
      |> Map.values()
      |> Enum.filter(fn p -> tag in p.tags end)
      |> Enum.map(&Map.drop(&1, [:content]))
    {:reply, posts, state}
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

    tags = meta["tags"]
    |> String.replace(["[", "]"], "")
    |> String.split(",")
    |> Enum.map(&String.trim/1)

    %{
      title: meta["title"],
      slug: meta["slug"],
      date: meta["date"],
      tags: tags,
      content: body
    }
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

  def list_posts(), do: GenServer.call(__MODULE__, :list_posts)
  def get_post(slug), do: GenServer.call(__MODULE__, {:get_post, slug})
  def get_tag(tag), do: GenServer.call(__MODULE__, {:get_tag, tag})
end
