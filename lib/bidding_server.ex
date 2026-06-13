defmodule BiddingServer do

  @max_money 10_000_000
  @total_items 100
  @total_customer 50

  @moduledoc """
  Documentation for `BiddingServer`.
  """
  @spec main() :: :ok
  def main do
    IO.puts("Starting")
    # Start to define some item
    define_item()
    SessionBid.start_link()
    SessionBid.start_session()
    tasks = bombard_bids()

    Enum.each(tasks, fn task -> Task.await(task, 60_000) end)

    # Winner announcement
    Enum.each(1..@total_items, fn item_id ->
      # item = Catalog.get_items(item_id)
      winner = SessionBid.get_highest_bid_for_item(item_id)
      IO.inspect(winner, label: "Winner for #{item_id}")
      # IO.puts("Winner for item #{item_id} is #{winner.customer_id} with price of #{winner.bid_price}")
    end)

    IO.puts("Finishing")
  end

  @spec define_item() :: Agent.on_start()
  def define_item do
    items = Enum.map(1..@total_items, fn index ->
      %Item{id: "item_#{index}", name: "Auction Item #{index}", category: Enum.random(Item.categories()), description: "A random item number ##{index}", owner_id: Enum.random(1..3)}
    end)
    # dump it all on an Agent
    Catalog.start_link(items)
  end

  @doc """
  This part is going to just spawn like x separate process, each will bombard our function with bidding.
  All will be stored in memory of the bid process.
  """
  @spec user_bidding([Item.t()], pos_integer(), pos_integer()) :: no_return()
  def user_bidding(interested_items, capital, user_id) do
    Enum.each(interested_items, fn item ->
      highest_bid = SessionBid.get_highest_bid_for_item(item.id)
      cond do
        highest_bid != nil and highest_bid.customer_id == user_id -> :ok
        true ->
          current_price = if highest_bid, do: highest_bid.bid_price, else: 100
          new_bid_price = current_price + Enum.random(500..5000)

          if new_bid_price <= capital do
            new_bid = %Bid{
              id: System.unique_integer([:positive]),
              bid_price: new_bid_price,
              item_id: item.id,
              customer_id: user_id,
              inserted_at: DateTime.utc_now()
            }
            SessionBid.add_bid(new_bid)
            IO.puts("User #{user_id} placed a bid of #{new_bid_price} on #{item.name} (outbid #{current_price})")
          else
            :ok
          end
      end
    end)
    Process.sleep(100)
    if SessionBid.session_status() == :open do
      user_bidding(interested_items, capital, user_id)
    end
  end

  @spec bombard_bids() :: :ok
  def bombard_bids() do
    all_items = Catalog.get_items()
    Enum.map(1..@total_customer, fn user_id ->
      Task.async(fn ->
        interested_items = Enum.take_random(all_items, 3)
        capital = Enum.random(100..@max_money)
        user_bidding(interested_items, capital, user_id)
      end)
    end)
  end

end
