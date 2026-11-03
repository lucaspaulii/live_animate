defmodule DevWeb.AppWeb.OnceDemoLive do
  @moduledoc """
  `once` showcase — entrance animations that don't replay on remount.

  Two routes (`/once` and `/once/page-b`) render the same persistent sidebar. This
  dev app does NOT wrap its routes in a shared `live_session`, so a `<.link navigate>`
  between the two is a full page reload — every hook re-mounts and every `animate`
  entrance re-fires. That's the exact condition `once` is for.

  Side by side: the left column's staggered cascade replays on every navigation; the
  right column (same animation + `once`) plays once per session, then snaps to rest.
  Click "Go to the other page" a few times and watch the difference. Open a fresh tab
  to reset the `:session`-scoped flag and see the right column play once more.
  """
  use DevWeb.AppWeb, :live_view

  @nav [
    %{id: "dashboard", label: "Dashboard", icon: "hero-home"},
    %{id: "projects", label: "Projects", icon: "hero-rectangle-stack"},
    %{id: "activity", label: "Activity", icon: "hero-bolt"},
    %{id: "team", label: "Team", icon: "hero-users"},
    %{id: "settings", label: "Settings", icon: "hero-cog-6-tooth"}
  ]

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, nav: @nav, page_title: "once — no-replay entrances")}
  end

  # Which of the two demo pages are we on, and where does "the other page" go?
  defp this_page(:page_b), do: %{label: "Page B", other_label: "Page A", other_path: "/once"}
  defp this_page(_), do: %{label: "Page A", other_label: "Page B", other_path: "/once/page-b"}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, this_page(assigns.live_action))

    ~H"""
    <div class="mx-auto max-w-5xl space-y-10 px-5 py-16 sm:py-24">
      <header class="flex flex-col gap-6 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 class="mb-3 text-4xl font-semibold tracking-tight sm:text-5xl">
            <code class="rounded bg-base-200 px-2 py-0.5 text-3xl sm:text-4xl">once</code>
            — no-replay entrances
          </h1>
          <p class="max-w-2xl text-base leading-relaxed text-base-content/60">
            Both sidebars animate in on mount. Navigating here is a full page reload
            (no shared <code>live_session</code>), so both re-mount. The left one replays
            its staggered cascade every time; the right one plays <strong class="font-semibold text-base-content/80">once per session</strong>,
            then snaps to rest.
          </p>
        </div>
        <.link
          navigate="/"
          class="btn btn-sm shrink-0 gap-2 rounded-full border-base-300 bg-base-100 shadow-sm"
        >
          <.icon name="hero-arrow-left" class="size-4" /> Demo
        </.link>
      </header>

      <div class="flex flex-wrap items-center gap-3">
        <span class="text-sm text-base-content/60">
          You are on <strong class="text-base-content/80">{@page.label}</strong>.
        </span>
        <.link
          navigate={@page.other_path}
          class="btn btn-primary btn-sm gap-2 rounded-full shadow-sm"
        >
          Go to {@page.other_label} <.icon name="hero-arrow-right" class="size-4" />
        </.link>
        <button
          type="button"
          id="once-replay"
          phx-hook=".Reset"
          class="btn btn-sm gap-2 rounded-full border-base-300 bg-base-100 shadow-sm"
        >
          <.icon name="hero-arrow-path" class="size-4" /> Replay entrance
        </button>
      </div>

      <p class="text-sm leading-relaxed text-base-content/50">
        The right column plays its entrance the <strong class="text-base-content/70">first</strong>
        time you load it this session, then skips on every later navigation — so after the first
        visit both columns look settled. Hit
        <strong class="text-base-content/70">Replay entrance</strong>
        (clears the <code>:session</code> flag and reloads) to watch the first-load difference:
        the right cascades in once, the left cascades <em>every</em> navigation.
      </p>

      <script :type={Phoenix.LiveView.ColocatedHook} name=".Reset">
        export default {
          mounted() {
            this.el.addEventListener("click", () => {
              Object.keys(sessionStorage)
                .filter((k) => k.startsWith("lm-once:"))
                .forEach((k) => sessionStorage.removeItem(k))
              window.location.reload()
            })
          }
        }
      </script>

      <div class="grid gap-6 sm:grid-cols-2">
        <.sidebar
          nav={@nav}
          title="Without once"
          tone="replays every navigation"
          key_prefix="noonce"
          once={false}
        />
        <.sidebar
          nav={@nav}
          title="With once"
          tone="plays once per session"
          key_prefix="once"
          once={true}
        />
      </div>

      <p class="text-sm leading-relaxed text-base-content/50">
        Gesture animations (<code>hover</code>/<code>tap</code>/<code>drag</code>) never had this
        problem — they're event-driven. Only on-mount <code>animate</code> entrances replay, which
        is what <code>once</code> fixes.
      </p>
    </div>
    """
  end

  attr :nav, :list, required: true
  attr :title, :string, required: true
  attr :tone, :string, required: true
  attr :key_prefix, :string, required: true
  attr :once, :boolean, required: true

  defp sidebar(assigns) do
    ~H"""
    <section class="rounded-2xl border border-base-300 bg-base-100 p-5 shadow-sm">
      <div class="mb-4">
        <h2 class="text-lg font-semibold">{@title}</h2>
        <p class="text-sm text-base-content/50">{@tone}</p>
      </div>
      <nav class="flex flex-col gap-2">
        <%!-- remember_as keeps the flag stable per item across both pages; the id is
              per-column so the two sidebars don't share flags. --%>
        <.motion
          :for={item <- @nav}
          id={"#{@key_prefix}-#{item.id}"}
          animate="slide-right"
          stagger={70.0}
          once={@once}
          remember_as={if @once, do: "once-demo-#{item.id}"}
          tag="div"
        >
          <div class="flex items-center gap-3 rounded-xl border border-base-200 bg-base-200/40 px-4 py-2.5">
            <.icon name={item.icon} class="size-5 text-base-content/70" />
            <span class="text-sm font-medium">{item.label}</span>
          </div>
        </.motion>
      </nav>
    </section>
    """
  end
end
