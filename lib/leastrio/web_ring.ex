defmodule Leastrio.WebRing do
  @domains ~w(
    leastr.io
    chaecomplex.xyz
    zpashakhan.com
  )

  @domains_length length(@domains)

  def domains() do
    @domains
  end

  def next(domain), do: step(domain, 1)

  def previous(domain), do: step(domain, -1)

  defp step(domain, offset) do
    case Enum.find_index(@domains, &(&1 == domain)) do
      nil -> hd(@domains)
      idx -> Enum.at(@domains, Integer.mod(idx + offset, @domains_length))
    end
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
