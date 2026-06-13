defmodule Catalog do
  @doc """
  Start the catalog agent.
  """
  def start_link(initial_items \\ []) do
    Agent.start_link(fn -> initial_items end, name: __MODULE__)
  end

  def get_items do
    Agent.get(__MODULE__, fn items -> items end)
  end

  def get_items(id) do
    Agent.get(__MODULE__, fn items -> items.id == id end)
  end

  def add_item(%Item{} = item) do
    Agent.update(__MODULE__, fn items -> [item | items] end)
  end

  def get_counts do
    Agent.get(__MODULE__, fn items -> length(items) end)
  end

end
