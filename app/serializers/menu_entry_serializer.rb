class MenuEntrySerializer < ActiveModel::Serializer
  attributes :id, :price

  belongs_to :menu_item

  def price
    object.price_in_dollars
  end
end
