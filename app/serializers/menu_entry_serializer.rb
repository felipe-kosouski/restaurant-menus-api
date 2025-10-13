class MenuEntrySerializer < ActiveModel::Serializer
  attributes :id, :price, :menu_item

  def price
    object.price_in_dollars
  end

  def menu_item
    MenuItemSerializer.new(object.menu_item).attributes
  end
end
