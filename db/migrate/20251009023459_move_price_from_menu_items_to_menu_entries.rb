class MovePriceFromMenuItemsToMenuEntries < ActiveRecord::Migration[8.0]
  def change
    add_column :menu_entries, :price, :integer, null: false, default: 0

    remove_column :menu_items, :price, :decimal
  end
end
