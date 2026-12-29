defmodule UniledTest do
  use ExUnit.Case
  doctest Uniled

  test "greets the world" do
    assert Uniled.hello() == :world
  end
end
