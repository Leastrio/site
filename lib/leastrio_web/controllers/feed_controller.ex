defmodule LeastrioWeb.FeedController do
  use LeastrioWeb, :controller
  alias Leastrio.Blog

  @site "https://leastr.io"

  def index(conn, _params) do
    posts = Blog.list_posts() |> Enum.sort_by(& &1.date, :desc)

    updated =
      case posts do
        [newest | _] -> timestamp(newest.date)
        [] -> "2026-01-01T00:00:00Z"
      end

    xml = """
    <?xml version="1.0" encoding="utf-8"?>
    <feed xmlns="http://www.w3.org/2005/Atom">
      <title>leastrio</title>
      <subtitle>leastrio's blog</subtitle>
      <link href="#{@site}/feed.xml" rel="self" type="application/atom+xml"/>
      <link href="#{@site}/" rel="alternate" type="text/html"/>
      <id>#{@site}/</id>
      <updated>#{updated}</updated>
      <author>
        <name>Leastrio</name>
        <uri>#{@site}</uri>
      </author>
    #{Enum.map_join(posts, "\n", &entry/1)}
    </feed>
    """

    conn
    |> put_resp_content_type("application/xml")
    |> send_resp(200, xml)
  end

  defp entry(post) do
    url = "#{@site}/post/#{post.slug}"
    categories = Enum.map_join(post.tags, "\n    ", &~s(<category term="#{esc(&1)}"/>))

    """
      <entry>
        <title>#{esc(post.title)}</title>
        <link href="#{url}" rel="alternate" type="text/html"/>
        <id>#{url}</id>
        <published>#{timestamp(post.date)}</published>
        <updated>#{timestamp(post.date)}</updated>
        <summary>#{esc(post.summary)}</summary>
        #{categories}
      </entry>
    """
  end

  defp timestamp(date), do: "#{date}T00:00:00Z"

  defp esc(nil), do: ""
  defp esc(text), do: Plug.HTML.html_escape(text)
end
