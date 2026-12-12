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

    post "/upload/check", UploadController, :check
    post "/upload/start", UploadController, :start
    post "/upload/finish", UploadController, :finish
    get "/upload/list", UploadController, :list
    post "/upload/delete", UploadController, :delete

    get "/links", LinkController, :index
    post "/links", LinkController, :create
    post "/links/delete", LinkController, :delete
  end

  scope "/", LeastrioWeb do
    get "/feed.xml", FeedController, :index
    get "/s/:name", LinkController, :go
  end

  scope "/", LeastrioWeb do
    pipe_through :browser

    get "/*path", PageController, :index
  end
end
