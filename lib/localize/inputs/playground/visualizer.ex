if Code.ensure_loaded?(Plug.Router) do
  defmodule Localize.Inputs.Playground.Visualizer do
    @moduledoc """
    A web-based visualizer for `Localize.Inputs`.

    `Plug.Router` that can be mounted inside a Phoenix or Plug
    application, or run standalone during development via
    `Localize.Inputs.Playground.Visualizer.Standalone`.

    ## Views

    * `/input` — interactive number input demo.
    * `/parse` — cross-locale parsing table.
    * `/format` — cross-locale formatting table.
    * `/locale` — locale display data table.

    ## Enable flag

    `Localize.Inputs.Playground.Visualizer.Standalone.start/1` refuses to
    boot unless `:localize_inputs_playground, :visualizer` is set to `true`
    in config (or `enabled: true` is passed explicitly).
    Mounting under `forward/2` in a Phoenix router is not gated.

    """

    use Plug.Router

    plug(Plug.Logger, log: :debug)
    plug(:match)
    plug(Plug.Parsers, parsers: [:urlencoded], pass: ["text/*"])

    # Pull the locale from the `?locale=` query param (validated)
    # and set it for `Localize.get_locale/0` and our Gettext
    # backend so every `~t"…"` lookup uses the right locale.
    plug(Localize.Plug.PutLocale,
      from: [:query, :accept_language],
      param: "locale",
      gettext: [Localize.Inputs.Playground.Gettext]
    )

    plug(:dispatch)

    alias Localize.Inputs.Playground.Visualizer.Assets
    alias Localize.Inputs.Playground.Visualizer.DateInputView
    alias Localize.Inputs.Playground.Visualizer.FormatView
    alias Localize.Inputs.Playground.Visualizer.InputView
    alias Localize.Inputs.Playground.Visualizer.LocaleView
    alias Localize.Inputs.Playground.Visualizer.MoneyInputView
    alias Localize.Inputs.Playground.Visualizer.ParseView
    alias Localize.Inputs.Playground.Visualizer.UnitInputView

    get "/" do
      base = base_path(conn)

      conn
      |> Plug.Conn.put_resp_header("location", base <> "/number/input")
      |> Plug.Conn.send_resp(302, "")
    end

    # ── Number section ───────────────────────────────────────

    get "/number" do
      base = base_path(conn)

      conn
      |> Plug.Conn.put_resp_header("location", base <> "/number/input")
      |> Plug.Conn.send_resp(302, "")
    end

    get "/number/input" do
      params = parse_params(conn, :input)
      html(conn, InputView.render(params, base_path(conn)))
    end

    get "/number/parse" do
      params = parse_params(conn, :parse)
      html(conn, ParseView.render(params, base_path(conn)))
    end

    get "/number/format" do
      params = parse_params(conn, :format)
      html(conn, FormatView.render(params, base_path(conn)))
    end

    get "/number/locale" do
      params = parse_params(conn, :locale)
      html(conn, LocaleView.render(params, base_path(conn)))
    end

    # ── Unit section ─────────────────────────────────────────

    get "/unit" do
      base = base_path(conn)

      conn
      |> Plug.Conn.put_resp_header("location", base <> "/unit/input")
      |> Plug.Conn.send_resp(302, "")
    end

    get "/unit/input" do
      params = parse_params(conn, :unit_input)
      html(conn, UnitInputView.render(params, base_path(conn)))
    end

    # ── Money section ────────────────────────────────────────

    get "/money" do
      base = base_path(conn)

      conn
      |> Plug.Conn.put_resp_header("location", base <> "/money/input")
      |> Plug.Conn.send_resp(302, "")
    end

    get "/money/input" do
      params = parse_params(conn, :money_input)
      html(conn, MoneyInputView.render(params, base_path(conn)))
    end

    # ── Date section ─────────────────────────────────────────

    get "/date" do
      base = base_path(conn)

      conn
      |> Plug.Conn.put_resp_header("location", base <> "/date/input")
      |> Plug.Conn.send_resp(302, "")
    end

    get "/date/input" do
      params = parse_params(conn, :date_input)
      html(conn, DateInputView.render(:input, params, base_path(conn)))
    end

    get "/date/range" do
      params = parse_params(conn, :date_range)
      html(conn, DateInputView.render(:range, params, base_path(conn)))
    end

    get "/date/range-picker" do
      params = parse_params(conn, :date_range_picker)
      html(conn, DateInputView.render(:range_picker, params, base_path(conn)))
    end

    get "/date/live" do
      params = parse_params(conn, :date_live)
      html(conn, DateInputView.render(:live, params, base_path(conn)))
    end

    get "/assets/style.css" do
      conn
      |> Plug.Conn.put_resp_content_type("text/css")
      |> Plug.Conn.put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> Plug.Conn.send_resp(200, Assets.css())
    end

    get "/assets/localize_inputs.css" do
      conn
      |> Plug.Conn.put_resp_content_type("text/css")
      |> Plug.Conn.put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> Plug.Conn.send_resp(200, Assets.component_css())
    end

    get "/assets/localize_inputs.js" do
      conn
      |> Plug.Conn.put_resp_content_type("application/javascript")
      |> Plug.Conn.put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> Plug.Conn.send_resp(200, Assets.component_js())
    end

    get "/assets/localize_number_inputs.js" do
      conn
      |> Plug.Conn.put_resp_content_type("application/javascript")
      |> Plug.Conn.put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> Plug.Conn.send_resp(200, Assets.number_js())
    end

    get "/assets/localize_datetime_inputs.js" do
      conn
      |> Plug.Conn.put_resp_content_type("application/javascript")
      |> Plug.Conn.put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> Plug.Conn.send_resp(200, Assets.date_js())
    end

    get "/assets/money_input.js" do
      conn
      |> Plug.Conn.put_resp_content_type("application/javascript")
      |> Plug.Conn.put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> Plug.Conn.send_resp(200, Assets.money_js())
    end

    get "/assets/logo.png" do
      conn
      |> Plug.Conn.put_resp_content_type("image/png")
      |> Plug.Conn.put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> Plug.Conn.send_resp(200, Assets.logo_png())
    end

    match _ do
      send_resp(conn, 404, "Not found")
    end

    # ---- helpers ---------------------------------------------------------

    defp html(conn, iodata) do
      conn
      |> Plug.Conn.put_resp_content_type("text/html")
      |> Plug.Conn.send_resp(200, IO.iodata_to_binary(iodata))
    end

    defp base_path(%Plug.Conn{script_name: []}), do: ""
    defp base_path(%Plug.Conn{script_name: segments}), do: "/" <> Enum.join(segments, "/")

    defp parse_params(%Plug.Conn{} = conn, view),
      do: parse_params(conn.params, view, conn.assigns)

    defp parse_params(params, :input, assigns) do
      deployment_default = default_locale(assigns)
      locale = param_locale(params, "locale", deployment_default)

      %{
        locale: locale,
        deployment_default_locale: deployment_default,
        number_input: blank_default(Map.get(params, "number_input"), nil)
      }
    end

    defp parse_params(params, :parse, _assigns) do
      %{input: blank_default(Map.get(params, "input"), "1,234.56")}
    end

    defp parse_params(params, :format, _assigns) do
      %{amount: blank_default(Map.get(params, "amount"), "1234567.89")}
    end

    defp parse_params(_params, :locale, _assigns) do
      %{}
    end

    defp parse_params(params, :unit_input, assigns) do
      deployment_default = default_locale(assigns)
      locale = param_locale(params, "locale", deployment_default)
      category = blank_default(Map.get(params, "category"), "length")

      unit_input =
        params
        |> Map.get("unit_input")
        |> blank_default(nil)
        |> reset_stale_unit(category, locale, Map.get(params, "previous_locale"))

      %{
        locale: locale,
        deployment_default_locale: deployment_default,
        category: category,
        unit_input: unit_input
      }
    end

    defp parse_params(params, :money_input, assigns) do
      deployment_default = default_locale(assigns)
      locale = param_locale(params, "locale", deployment_default)
      default_currency = money_default_currency(params, locale)

      %{
        locale: locale,
        deployment_default_locale: deployment_default,
        default_currency: default_currency,
        picker: money_picker(params),
        preferred_currencies: money_preferred_currencies(params),
        money_input: money_input_value(params, default_currency)
      }
    end

    defp parse_params(params, :date_input, assigns) do
      deployment_default = default_locale(assigns)
      locale = param_locale(params, "locale", deployment_default)
      calendar_str = Map.get(params, "calendar")

      %{
        locale: locale,
        deployment_default_locale: deployment_default,
        calendar: validate_calendar(calendar_str),
        value: prefer_iso(params, "date")
      }
    end

    defp parse_params(params, :date_range, assigns) do
      deployment_default = default_locale(assigns)
      locale = param_locale(params, "locale", deployment_default)
      calendar_str = Map.get(params, "calendar")

      %{
        locale: locale,
        deployment_default_locale: deployment_default,
        calendar: validate_calendar(calendar_str),
        value_from: prefer_iso(params, "trip_from"),
        value_to: prefer_iso(params, "trip_to")
      }
    end

    defp parse_params(params, :date_range_picker, assigns) do
      deployment_default = default_locale(assigns)
      locale = param_locale(params, "locale", deployment_default)
      calendar_str = Map.get(params, "calendar")
      trip = Map.get(params, "trip") || %{}

      %{
        locale: locale,
        deployment_default_locale: deployment_default,
        calendar: validate_calendar(calendar_str),
        value_from: prefer_iso(trip, "from"),
        value_to: prefer_iso(trip, "to")
      }
    end

    defp parse_params(_params, :date_live, assigns) do
      deployment_default = default_locale(assigns)
      %{deployment_default_locale: deployment_default}
    end

    # The picker submits BOTH the user-visible (`<field>`) and
    # the canonical ISO (`<field>_iso`) carrier. Prefer the ISO
    # when present and valid — it round-trips perfectly across
    # every calendar/locale and isn't subject to browser
    # `Intl.DateTimeFormat` quirks (e.g. month names rendered
    # as "Mo3" instead of "Heshvan" when the browser lacks
    # full calendar data).
    defp prefer_iso(params, field) do
      iso = blank_default(Map.get(params, "#{field}_iso"), nil)
      visible = blank_default(Map.get(params, field), nil)

      case iso && Date.from_iso8601(iso) do
        {:ok, _} -> iso
        _ -> visible
      end
    end

    # The `calendar` param carries a calendar module's name, which is
    # matched against the calendars the date pages offer. Comparing
    # the strings builds no atom from the param, and the result is a
    # module, which is what the components take.
    defp validate_calendar(name) when is_binary(name) do
      Enum.find(DateInputView.calendars(), Calendar.ISO, &(inspect(&1) == name))
    end

    defp validate_calendar(_name), do: Calendar.ISO

    # The unit form carries the selected unit on every submit,
    # including the reactive submits fired by the locale and
    # category selects. Left alone, switching category to
    # "mass" keeps "meter" selected and switching locale from
    # en to de keeps the US "inch" instead of the metric
    # default. Blank the carried unit in both cases so
    # `unit_input/1` falls back to the first preferred unit for
    # the new locale + category.
    defp reset_stale_unit(%{} = unit_input, category, locale, previous_locale) do
      if retain_unit?(Map.get(unit_input, "unit"), category, locale, previous_locale) do
        unit_input
      else
        Map.put(unit_input, "unit", "")
      end
    end

    defp reset_stale_unit(unit_input, _category, _locale, _previous_locale), do: unit_input

    defp retain_unit?(unit, category, locale, previous_locale) do
      is_binary(unit) and unit != "" and
        unit_in_category?(unit, category) and
        locale_unchanged?(locale, previous_locale)
    end

    # Categories partition the unit space, so a unit that
    # doesn't resolve to the selected category is stale by
    # definition. This also covers hand-edited and shared URLs,
    # which carry no previous state to compare against.
    # `unit_category/1` reports unparseable and unknown units as
    # `{:error, _}` rather than raising, so garbage in the query
    # string falls through to the locale default.
    defp unit_in_category?(unit, category) do
      match?({:ok, ^category}, Localize.Unit.unit_category(unit))
    end

    # `previous_locale` is a hidden field present only on
    # submits from the form. A hand-typed or shared URL has no
    # previous state, so its unit is taken at face value.
    defp locale_unchanged?(_locale, nil), do: true
    defp locale_unchanged?(_locale, ""), do: true
    defp locale_unchanged?(locale, previous_locale), do: to_string(locale) == previous_locale

    # NEVER call `String.to_atom/1` on URL/form params —
    # atoms aren't garbage collected and an attacker
    # spraying unique codes could exhaust the atom table.
    # Fall back to locale-derived currency for unknown
    # codes (CLDR-known currencies are already-existing
    # atoms via the Money/ex_money tables).
    defp money_default_currency(params, locale) do
      case blank_default(Map.get(params, "default_currency"), nil) do
        nil ->
          derive_currency_from_locale(locale)

        code ->
          try do
            String.to_existing_atom(code)
          rescue
            ArgumentError -> derive_currency_from_locale(locale)
          end
      end
    end

    defp money_input_value(params, default_currency) do
      case Map.get(params, "money_input") do
        %{} = map ->
          %{
            "amount" => Map.get(map, "amount") || "",
            "currency" => money_currency(Map.get(map, "currency"), default_currency)
          }

        amount when is_binary(amount) and amount != "" ->
          %{"amount" => amount, "currency" => to_string(default_currency)}

        _ ->
          nil
      end
    end

    # An empty `"currency"` (the picker's hidden carrier
    # before the user selects anything) would become the
    # `:""` atom downstream and crash `Money.Input.Components`.
    # Fall back to the default whenever the form hasn't yet
    # carried a non-empty currency.
    defp money_currency(raw, _default) when is_binary(raw) and raw != "", do: raw
    defp money_currency(_raw, default), do: to_string(default)

    # Default the picker to ON for the initial view; honour
    # the user's choice once the form has been submitted.
    # The form always carries `submitted=1`, so its absence
    # marks a first visit.
    defp money_picker(params) do
      case Map.get(params, "submitted") do
        nil -> true
        _ -> Map.get(params, "picker") == "1"
      end
    end

    # Sensible default: USD/EUR/GBP/JPY (the four most-traded
    # currencies). On first visit (no `submitted` param) use
    # the defaults; once the user has submitted, honour
    # whatever they typed (including emptying the field).
    defp money_preferred_currencies(params) do
      case Map.get(params, "submitted") do
        nil -> default_preferred_currencies()
        _ -> parse_preferred_currencies(Map.get(params, "preferred"))
      end
    end

    defp default_preferred_currencies, do: [:USD, :EUR, :GBP, :JPY]

    # Parse a comma-separated list of ISO currency codes from
    # a URL/form value. Uses `String.to_existing_atom/1` per
    # the atom-safety rule — unknown / typo'd codes are
    # silently dropped, the rest pass through. Empty list is
    # respected (user intentionally cleared the field).
    defp parse_preferred_currencies(nil), do: []
    defp parse_preferred_currencies(""), do: []

    defp parse_preferred_currencies(binary) when is_binary(binary) do
      binary
      |> String.split(~r/[\s,]+/, trim: true)
      |> Enum.map(&String.upcase/1)
      |> Enum.flat_map(fn code ->
        try do
          [String.to_existing_atom(code)]
        rescue
          ArgumentError -> []
        end
      end)
    end

    defp parse_preferred_currencies(_), do: []

    defp derive_currency_from_locale(locale) do
      # `Money.Input.Currency.currency_for_locale/2` returns
      # `currency: nil` unless you explicitly pass a currency,
      # so use the locale's territory to pick its current
      # tender. Territory `:currency` lists are ordered with
      # the active tender first.
      with {:ok, language_tag} <- Localize.validate_locale(locale),
           territory when not is_nil(territory) <- language_tag.territory,
           {:ok, info} <- Localize.Territory.info(territory),
           currencies when is_list(currencies) <- Map.get(info, :currency) do
        active_currency(currencies) || :USD
      else
        _ -> :USD
      end
    rescue
      _ -> :USD
    end

    # Pick the first currency in a territory's currency list
    # that's currently tendered (no `:to` date, `:tender`
    # not false). `Localize.Territory.info/1` returns a
    # keyword list ordered with the active tender first.
    defp active_currency(currencies) when is_list(currencies) do
      Enum.find_value(currencies, fn {code, meta} ->
        cond do
          Map.get(meta, :tender) == false -> nil
          Map.has_key?(meta, :to) -> nil
          true -> code
        end
      end)
    end

    defp param_locale(params, key, default) do
      case Map.get(params, key) do
        nil -> default
        "" -> default
        value when is_binary(value) -> validate_locale(value) || default
      end
    end

    defp blank_default(nil, default), do: default
    defp blank_default("", default), do: default
    defp blank_default(value, _), do: value

    defp default_locale(assigns) do
      validate_locale(stringify_locale(assigns[:locale])) ||
        stringify_locale(safe_get_locale())
    end

    defp safe_get_locale do
      Localize.get_locale()
    rescue
      _ -> nil
    end

    defp stringify_locale(nil), do: nil
    defp stringify_locale(locale) when is_binary(locale), do: locale
    defp stringify_locale(locale) when is_atom(locale), do: Atom.to_string(locale)
    defp stringify_locale(%{canonical_locale_id: id}) when is_binary(id), do: id
    defp stringify_locale(_), do: nil

    defp validate_locale(nil), do: nil

    defp validate_locale(locale) do
      case Localize.validate_locale(locale) do
        {:ok, _tag} -> locale
        _ -> nil
      end
    rescue
      _ -> nil
    end
  end
end
