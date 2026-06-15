defmodule LeastrioWeb.PostController do
  use LeastrioWeb, :controller

  def index(conn, _params) do
    posts = Leastrio.Blog.list_posts()
    json(conn, posts)
  end

  def show(conn, %{"slug" => slug}) do
    case Leastrio.Blog.get_post(slug) do
      nil -> conn |> put_status(404) |> json(%{error: "Post not found"})
      post -> json(conn, post)
    end
  end

  def tag(conn, %{"tag" => tag}) do
    case Leastrio.Blog.get_tag(tag) do
      [] -> conn |> put_status(404) |> json(%{error: "Tag not found"})
      posts -> json(conn, posts)
    end
  end
end
