defmodule DevWeb.AppWeb.PageControllerTest do
  use DevWeb.AppWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    # `/` renders the LiveAnimate demo (DemoLive), not the default Phoenix landing.
    assert html_response(conn, 200) =~ "LiveAnimate Demo"
  end
end
