defmodule Bid do

  defstruct [
    :id,
    :bid_price,
    :session_id,
    :item_id,
    :customer_id,
    :inserted_at
  ]

  @type t :: %__MODULE__{
    id: pos_integer(),
    bid_price: pos_integer(),
    session_id: pos_integer() | nil,
    item_id: pos_integer(),
    customer_id: pos_integer(),
    inserted_at: DateTime
  }

end
