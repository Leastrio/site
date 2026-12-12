defmodule LeastrioWeb.UploadController do
  use LeastrioWeb, :controller

  plug LeastrioWeb.Plugs.RateLimit, bucket: :upload_min, limit: 30, per: 60_000
  plug LeastrioWeb.Plugs.RequireToken

  @piece 50 * 1024 * 1024
  @link_life 6 * 60 * 60

  def check(conn, _params), do: send_resp(conn, 204, "")

  def start(conn, %{"filename" => name, "size" => size, "type" => type})
      when is_binary(name) and is_binary(type) and is_integer(size) and size > 0 and
             size <= @piece * 10_000 do
    r2 = Application.fetch_env!(:leastrio, :r2)
    key = object_key(name)
    url = "#{r2[:public_url]}/#{key}"

    if size <= @piece do
      json(conn, %{url: url, put: sign(r2, key, [], [{"content-type", type}])})
    else
      case create_multipart(r2, key, type) do
        {:ok, id} ->
          pieces = div(size - 1, @piece) + 1
          links = for n <- 1..pieces, do: sign(r2, key, partNumber: n, uploadId: id)
          json(conn, %{url: url, key: key, upload_id: id, piece_size: @piece, pieces: links})

        :error ->
          conn |> put_status(502) |> json(%{error: "r2 would not start the upload"})
      end
    end
  end

  def start(conn, _params) do
    conn |> put_status(400) |> json(%{error: "need a filename, type and size"})
  end

  def finish(conn, %{"key" => key, "upload_id" => id, "etags" => etags})
      when is_binary(key) and is_binary(id) and is_list(etags) do
    r2 = Application.fetch_env!(:leastrio, :r2)

    if valid_key?(key) and Enum.all?(etags, &valid_etag?/1) do
      case Req.post(r2_url(r2, key, uploadId: id),
             body: complete_xml(etags),
             aws_sigv4: creds(r2),
             retry: false
           ) do
        {:ok, %{status: 200, body: body}} when is_binary(body) ->
          if body =~ "<Error>",
            do: conn |> put_status(502) |> json(%{error: "r2 could not join the pieces"}),
            else: json(conn, %{url: "#{r2[:public_url]}/#{key}"})

        _ ->
          conn |> put_status(502) |> json(%{error: "r2 could not join the pieces"})
      end
    else
      conn |> put_status(400) |> json(%{error: "bad key or etags"})
    end
  end

  def finish(conn, _params) do
    conn |> put_status(400) |> json(%{error: "need key, upload_id and etags"})
  end

  def list(conn, _params) do
    r2 = Application.fetch_env!(:leastrio, :r2)

    case list_all(r2, nil, []) do
      {:ok, files} ->
        files =
          files
          |> Enum.sort_by(& &1.modified, :desc)
          |> Enum.map(
            &Map.put(
              &1,
              :url,
              "#{r2[:public_url]}/#{URI.encode(&1.key, fn c -> c == ?/ or URI.char_unreserved?(c) end)}"
            )
          )

        json(conn, %{files: files})

      :error ->
        conn |> put_status(502) |> json(%{error: "r2 would not list the bucket"})
    end
  end

  defp list_all(r2, token, acc) do
    query = [{:"list-type", 2} | if(token, do: [{:"continuation-token", token}], else: [])]
    url = "https://#{r2[:account_id]}.r2.cloudflarestorage.com/#{r2[:bucket]}"

    params =
      Enum.map_join(query, "&", fn {k, v} ->
        "#{k}=#{URI.encode(to_string(v), &URI.char_unreserved?/1)}"
      end)

    case Req.get("#{url}?#{params}", aws_sigv4: creds(r2), retry: false) do
      {:ok, %{status: 200, body: body}} when is_binary(body) ->
        {files, next} = parse_list(body)
        if next, do: list_all(r2, next, acc ++ files), else: {:ok, acc ++ files}

      _ ->
        :error
    end
  end

  def parse_list(xml) do
    files =
      for [_, item] <- Regex.scan(~r{<Contents>(.*?)</Contents>}s, xml) do
        %{
          key: xml_field(item, "Key"),
          size: String.to_integer(xml_field(item, "Size")),
          modified: xml_field(item, "LastModified")
        }
      end

    next =
      if xml =~ "<IsTruncated>true</IsTruncated>", do: xml_field(xml, "NextContinuationToken")

    {files, next}
  end

  defp xml_field(xml, tag) do
    [_, value] = Regex.run(~r{<#{tag}>(.*?)</#{tag}>}s, xml)

    value
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&quot;", "\"")
    |> String.replace("&apos;", "'")
    |> String.replace("&amp;", "&")
  end

  def delete(conn, %{"key" => key}) when is_binary(key) and key != "" do
    r2 = Application.fetch_env!(:leastrio, :r2)

    if String.contains?(key, "..") or String.starts_with?(key, "/") do
      conn |> put_status(400) |> json(%{error: "bad key"})
    else
      case Req.delete(r2_url(r2, key), aws_sigv4: creds(r2), retry: false) do
        {:ok, %{status: status}} when status in [200, 204] -> json(conn, %{deleted: key})
        _ -> conn |> put_status(502) |> json(%{error: "r2 would not delete it"})
      end
    end
  end

  def delete(conn, _params) do
    conn |> put_status(400) |> json(%{error: "need a key"})
  end

  defp create_multipart(r2, key, type) do
    case Req.post(r2_url(r2, key) <> "?uploads",
           headers: [{"content-type", type}],
           aws_sigv4: creds(r2),
           retry: false
         ) do
      {:ok, %{status: 200, body: body}} when is_binary(body) ->
        case Regex.run(~r{<UploadId>(.+?)</UploadId>}, body) do
          [_, id] -> {:ok, id}
          _ -> :error
        end

      _ ->
        :error
    end
  end

  def sign(r2, key, query, headers \\ []) do
    (creds(r2) ++
       [
         method: :put,
         url: r2_url(r2, key),
         query: query,
         headers: headers,
         expires: @link_life,
         datetime: DateTime.utc_now()
       ])
    |> Req.Utils.aws_sigv4_url()
    |> URI.to_string()
  end

  def r2_url(r2, key, query \\ []) do
    path = URI.encode(key, &(&1 == ?/ or URI.char_unreserved?(&1)))
    url = "https://#{r2[:account_id]}.r2.cloudflarestorage.com/#{r2[:bucket]}/#{path}"

    params =
      Enum.map_join(query, "&", fn {k, v} ->
        "#{k}=#{URI.encode(to_string(v), &URI.char_unreserved?/1)}"
      end)

    if params == "", do: url, else: "#{url}?#{params}"
  end

  def complete_xml(etags) do
    parts =
      for {etag, n} <- Enum.with_index(etags, 1) do
        "<Part><PartNumber>#{n}</PartNumber><ETag>#{etag}</ETag></Part>"
      end

    IO.iodata_to_binary(["<CompleteMultipartUpload>", parts, "</CompleteMultipartUpload>"])
  end

  defp creds(r2) do
    [
      service: :s3,
      region: "auto",
      access_key_id: r2[:access_key_id],
      secret_access_key: r2[:secret_access_key]
    ]
  end

  defp valid_key?(key), do: key =~ ~r/^[a-z0-9][a-z0-9.-]*$/
  defp valid_etag?(etag), do: is_binary(etag) and etag =~ ~r/^"?[0-9a-fA-F-]+"?$/

  def object_key(filename) do
    ext = filename |> Path.extname() |> String.downcase() |> String.replace(~r/[^a-z0-9.]/, "")

    base =
      filename
      |> Path.rootname()
      |> String.downcase()
      |> String.replace(~r/[^a-z0-9]+/, "-")
      |> String.trim("-")
      |> String.slice(0, 60)

    base = if base == "", do: "upload", else: base
    suffix = :crypto.strong_rand_bytes(3) |> Base.encode32(case: :lower, padding: false)

    "#{base}-#{suffix}#{ext}"
  end
end
