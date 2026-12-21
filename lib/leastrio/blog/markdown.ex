defmodule Leastrio.Blog.Markdown do
  @widgets ~w(keymap bytes mailbox)

  @callouts %{
    note: {"note", "#4a7c9b", "✎ note"},
    tip: {"tip", "#2d8a2d", "✦ tip"},
    warning: {"warning", "#c46a2b", "⚠ warning"}
  }

  @options [
    extension: [table: true, strikethrough: true, autolink: true, tasklist: true, alerts: true],
    render: [unsafe: true],
    syntax_highlight: [engine: :lumis, opts: [formatter: :html_linked]]
  ]

  def to_html(markdown) do
    markdown
    |> MDEx.parse_document!(@options)
    |> Map.update!(:nodes, &blocks/1)
    |> MDEx.to_html!(@options)
  end

  defp blocks(nodes), do: Enum.flat_map(nodes, &block/1)

  defp block(%MDEx.CodeBlock{info: info, literal: code} = node) do
    {lang, label} = split_info(info)

    if lang in @widgets do
      [
        raw(
          ~s(<div class="widget rough" data-stroke="#6b4e8d" data-widget="#{lang}" data-src="#{escape(code)}"></div>)
        )
      ]
    else
      [
        raw(
          ~s(<div class="code-block rough" data-stroke="#2d2d2d"><span class="code-tab">#{escape(label)}</span><button type="button" class="copy-btn">copy</button>)
        ),
        %{node | info: lang},
        raw("</div>")
      ]
    end
  end

  defp block(%MDEx.Alert{alert_type: type, nodes: nodes}) do
    case Map.fetch(@callouts, type) do
      {:ok, {kind, stroke, label}} ->
        [
          raw(
            ~s(<div class="callout callout-#{kind} rough" data-stroke="#{stroke}"><span class="callout-tape" aria-hidden="true"></span><span class="callout-label">#{label}</span>)
          )
          | blocks(nodes)
        ] ++ [raw("</div>")]

      :error ->
        [%MDEx.BlockQuote{nodes: blocks(nodes)}]
    end
  end

  defp block(%MDEx.Heading{level: level, nodes: inline}) do
    id = inline |> plain_text() |> slug()
    [raw(~s(<h#{level} id="#{id}">#{inline_html(inline)}</h#{level}>))]
  end

  defp block(%MDEx.Paragraph{} = node), do: [node]
  defp block(%{nodes: nodes} = node) when is_list(nodes), do: [%{node | nodes: blocks(nodes)}]
  defp block(node), do: [node]

  defp split_info(info) do
    case String.split(info) do
      [] -> {"", "text"}
      [lang] -> {lang, lang}
      [lang | rest] -> {lang, Enum.join(rest, " ")}
    end
  end

  defp inline_html(inline) do
    %MDEx.Document{nodes: [%MDEx.Paragraph{nodes: inline}]}
    |> MDEx.to_html!(@options)
    |> String.trim()
    |> String.replace_prefix("<p>", "")
    |> String.replace_suffix("</p>", "")
  end

  defp plain_text(nodes) do
    Enum.map_join(nodes, "", fn
      %{literal: text} when is_binary(text) -> text
      %{nodes: children} when is_list(children) -> plain_text(children)
      _ -> ""
    end)
  end

  defp slug(text) do
    text
    |> String.downcase()
    |> String.replace(~r/<[^>]+>/, "")
    |> String.replace(~r/[^a-z0-9]+/, "-")
    |> String.trim("-")
  end

  defp raw(html), do: %MDEx.Raw{literal: html}

  defp escape(text) do
    text
    |> String.replace("&", "&amp;")
    |> String.replace("<", "&lt;")
    |> String.replace(">", "&gt;")
    |> String.replace("\"", "&quot;")
    |> String.replace("'", "&#39;")
  end
end
