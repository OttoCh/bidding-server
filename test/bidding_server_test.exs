defmodule BiddingServerTest do
  use ExUnit.Case
  doctest BiddingServer

  test "greets the world" do
    assert BiddingServer.hello() == :world
  end
end
