defmodule Leastrio.WebRing do
  @domains ~w(
    leastr.io
    chaecomplex.xyz
    tralfamadore.dev
  )

  @domains_length length(@domains)

  def domains() do
    @domains
  end

  def next(domain) do
    idx = Enum.find_index(@domains, fn x -> x == domain end)
    Enum.at(@domains, rem((idx + 1), @domains_length))
  end

  def previous(domain) do
    idx = Enum.find_index(@domains, fn x -> x == domain end)
    Enum.at(@domains, rem((idx - 1), @domains_length))
  end

  def random(domain) do
    @domains
    |> List.delete(domain)
    |> Enum.random()
  end

  def to_url(domain) do
    %URI{scheme: "https", host: domain} |> URI.to_string()
  end
end
