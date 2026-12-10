defmodule Mix.Tasks.Blog.New do
  use Mix.Task
  @shortdoc "Creates a new blog post"

  def run([title]) do
    slug =
      title
      |> String.downcase()
      |> String.replace(~r/[^a-z0-9\s-]/, "")
      |> String.split()
      |> Enum.join("-")

    path = Path.join("priv/posts", "#{slug}.md")
    if File.exists?(path), do: Mix.raise("#{path} already exists")

    date = NaiveDateTime.local_now() |> NaiveDateTime.to_date()

    File.write!(path, """
    ---
    title: #{title}
    slug: #{slug}
    date: #{date}
    tags: []
    ---

    """)

    Mix.shell().info("created #{path}")
  end

  def run(_), do: Mix.raise(~s(usage: mix blog.new "Post Title"))
end
