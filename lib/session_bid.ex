defmodule SessionBid do
  @doc """
  This Agent is used to store what was all bidding done by others
  """

  @spec start_link() :: Agent.on_start()
  def start_link() do
    Agent.start_link(fn -> [] end, name: __MODULE__)
  end

  @spec add_bid(Bid.t()) :: :ok
  def add_bid(new_bid) do
    Agent.update(__MODULE__, fn bids -> [new_bid | bids] end)
  end

  @spec get_bid() :: [Bid.t()]
  def get_bid do
    Agent.get(__MODULE__, fn bids -> bids end)
  end

  @spec get_counts() :: non_neg_integer()
  def get_counts do
    Agent.get(__MODULE__, fn bids -> length(bids) end)
  end

  @spec get_highest_bid_for_item(String.t()) :: Bid.t() | nil
  def get_highest_bid_for_item(item_id) do
    Agent.get(__MODULE__, fn bids ->
      bids
      |> Enum.filter(fn bid -> bid.item_id == item_id end)
      |> case do
        [] -> nil
        item_bids -> Enum.max_by(item_bids, fn bid -> bid.bid_price end)
      end
    end)
  end

end
