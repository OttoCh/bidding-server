# Session Save: Elixir OTP Bidding Engine Plan

This file saves the context and planning from our session on **June 13, 2026**. Use this file to resume the session in your new project folder.

---

## 1. Concepts Learned So Far

### Structs & Types
* **Structs (`defstruct`)**: Defines the data structure. Keys are always atoms.
* **Typespecs (`@type t`)**: Defines the type signatures for static analysis. The `.t()` convention denotes the primary type of a module.
* **`::` Operator**: Used strictly in type specifications meaning "is defined as" or "has type".
* **`\\` Operator**: Used in function signatures to set default arguments.

### The `new` Constructor Pattern
In Elixir, `%ModuleName{}` only constructs raw maps. To add defaults, validations, or dynamic values (like timestamps), we use a `new/1` constructor:
```elixir
def new(attrs \\ []) do
  attrs = Map.new(attrs)
  %__MODULE__{
    # setup keys and defaults here
  }
end
```

---

## 2. The Bidding Engine Architecture (OTP)

We decided to build a **Bidding Engine** that runs entirely in-memory using **OTP (GenServers)**. This avoids database setup (PostgreSQL) and lets us leverage Elixir's fast, concurrent memory space.

### Core Architecture:
1. **`Bidding.Auction` (GenServer)**:
   * Each active auction has its own process.
   * State holds: item name, reserve price, current high bid, bid history, and end time.
   * Automatically manages its own countdown timer using `Process.send_after/3`.
2. **`Bidding.AuctionSupervisor` (DynamicSupervisor)**:
   * Spins up auction GenServers on demand.
3. **`Bidding.AuctionRegistry` (Registry)**:
   * Keeps track of all running auction processes by a simple name (e.g., `"auction:123"`) instead of tracking PIDs.

---

## 3. The Blueprint: `Bidding.Auction` GenServer

Here is the draft code we will implement in the new project:

```elixir
defmodule Bidding.Auction do
  use GenServer, restart: :transient

  # --- Struct & Type Specs ---
  
  defstruct [
    :id,
    :item_name,
    :reserve_price,
    current_bid: nil,
    current_bidder: nil,
    bids: [],
    ends_at: nil,
    status: :active # :active, :ended
  ]

  @type t :: %__MODULE__{
          id: String.t(),
          item_name: String.t(),
          reserve_price: pos_integer(),
          current_bid: pos_integer() | nil,
          current_bidder: String.t() | nil,
          bids: list({String.t(), pos_integer()}), # list of {user, amount}
          ends_at: DateTime.t(),
          status: :active | :ended
        }

  # --- Client API ---

  @doc "Starts an auction process."
  def start_link(attrs) do
    # We will register the process under a unique name using Registry later
    GenServer.start_link(__MODULE__, attrs)
  end

  @doc "Places a bid on the auction."
  def place_bid(pid, bidder_name, amount) do
    GenServer.call(pid, {:place_bid, bidder_name, amount})
  end

  @doc "Gets the current state of the auction."
  def get_status(pid) do
    GenServer.call(pid, :get_status)
  end

  # --- GenServer Callbacks ---

  @impl true
  def init(attrs) do
    # Initialize the state
    state = %__MODULE__{
      id: attrs[:id] || IO.inspect(self()),
      item_name: attrs[:item_name],
      reserve_price: attrs[:reserve_price],
      ends_at: attrs[:ends_at] || DateTime.add(DateTime.utc_now(), 60, :second) # default 60s auction
    }

    # Start the countdown timer to close the auction
    time_remaining_ms = DateTime.diff(state.ends_at, DateTime.utc_now(), :millisecond)
    Process.send_after(self(), :end_auction, max(0, time_remaining_ms))

    {:ok, state}
  end

  @impl true
  def handle_call({:place_bid, bidder, amount}, _from, state) do
    cond do
      state.status == :ended ->
        {:reply, {:error, "Auction has ended"}, state}

      amount <= (state.current_bid || state.reserve_price) ->
        {:reply, {:error, "Bid is too low"}, state}

      true ->
        new_state = %__MODULE__{
          state |
          current_bid: amount,
          current_bidder: bidder,
          bids: [{bidder, amount} | state.bids]
        }
        {:reply, {:ok, new_state}, new_state}
    end
  end

  @impl true
  def handle_call(:get_status, _from, state) do
    {:reply, state, state}
  end

  @impl true
  def handle_info(:end_auction, state) do
    IO.puts("--- Auction #{state.item_name} has ended! Winner: #{state.current_bidder || "None"} ---")
    {:noreply, %__MODULE__{state | status: :ended}}
  end
end
```

---

## Next Steps for the New Project:
1. Initialize a new Mix project: `mix new bidding_engine --sup` (the `--sup` flag includes the supervision tree setup).
2. Copy this file (`bidding_plan.md`) into the new project root.
3. Open a chat, mention this file, and say: *"I'm ready to build the Bidding Engine. Let's create the Auction GenServer."*
