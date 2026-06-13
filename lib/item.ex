defmodule Item do

  @categories [ :legendary, :rare, :uncommon ]

  defstruct [
    :id,
    :name,
    :category,
    :description,
    :owner_id
  ]

  @type t :: %__MODULE__{
    id: pos_integer(),
    name: String.t(),
    category: atom(),
    description: String.t(),
    owner_id: pos_integer()
  }

  def categories, do: @categories


end
