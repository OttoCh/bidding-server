defmodule SessionBid do

  use GenServer

  @doc """
  A gen server to handle the session of a bid
  """

  defstruct bids: [], status: :otp_internal

  @bidding_duration_millis 3_000

  @type t :: %__MODULE__{
    bids: [Bid.t()],
    status: :open | :closed
  }

  # --- GenServer Callback ---

  @impl true
  def init(initial_state) do
    {:ok, initial_state}
  end

  @impl true
  def handle_call({:add_bid, new_bid}, _from, state) do
    new_state = %{state | bids: [new_bid | state.bids]}
    {:reply, :ok, new_state}
  end

  @impl true
  def handle_call({:get_bid}, _from, state) do

    {:reply, state.bids, state}
  end

  @impl true
  def handle_call({:get_count}, _from, state) do
    count = length(state.bids)
    {:reply, count, state}
  end

  @impl true
  def handle_call({:get_highest_bid_by_item, item_id}, _from, state) do
    highest_bid =
      state.bids
      |> Enum.filter(fn bid -> bid.item_id == item_id end)
      |> Enum.max_by(fn bid -> bid.bid_price end, fn -> nil end)
    {:reply, highest_bid, state}
  end

  @impl true
  def handle_call(:session_status, _from, state) do
    {:reply, state.status, state}
  end

  @impl true
  def handle_call(:start_bidding, _from, state) do
    if state.status == :closed or state.status == :otp_internal do
      Process.send_after(self(), :close_bidding, @bidding_duration_millis)
      IO.puts("\n==============================================")
      IO.puts("BIDDING START!")
      IO.puts("==============================================")
      {:reply, :ok, %{state | status: :open}}
    else
      {:reply, {:error, :bidding_already_open}, state}
    end
  end

  @impl true
  def handle_info(:close_bidding, state) do
    IO.puts("\n==============================================")
    IO.puts("TIME'S UP!")
    IO.puts("==============================================")
    {:noreply, %{state | status: :closed}}
  end

  # --- Client API ---
  def start_link() do
    GenServer.start_link(__MODULE__, %__MODULE__{}, name: __MODULE__)
  end

  def add_bid(new_bid) do
    GenServer.call(__MODULE__, {:add_bid, new_bid})
  end

  def get_bid do
    GenServer.call(__MODULE__, {:get_bid})
  end

  def get_counts do
    GenServer.call(__MODULE__, {:get_count})
  end

  def get_highest_bid_for_item(item_id) do
    # IO.puts("Get highest bid for item #{item_id}")
    GenServer.call(__MODULE__, {:get_highest_bid_by_item, item_id})
  end

  def start_session do
    GenServer.call(__MODULE__, :start_bidding)
  end

  def session_status do
    GenServer.call(__MODULE__, :session_status)
  end

end
