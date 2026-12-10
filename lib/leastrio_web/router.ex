defmodule LeastrioWeb.Router do
  use LeastrioWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/ring", LeastrioWeb do
    pipe_through :browser

    get "/", RingController, :home
    get "/:domain/prev", RingController, :previous
    get "/:domain/next", RingController, :next
    get "/:domain/rand", RingController, :random
    get "/domains", RingController, :domains
  end

  scope "/api", LeastrioWeb do
    pipe_through :api

    get "/posts", PostController, :index
    get "/posts/:slug", PostController, :show

    get "/now", NowPlayingController, :show

    get "/stickers", StickerController, :get
    post "/stickers", StickerController, :place

    post "/visit", VisitController, :create
  end

  scope "/", LeastrioWeb do
    get "/feed.xml", FeedController, :index
  end

  scope "/", LeastrioWeb do
    pipe_through :browser

    get "/*path", PageController, :index
  end
end
