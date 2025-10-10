class Api::V1::MenuItemsController < ApplicationController
  before_action :set_menu, only: [ :index, :create ]
  before_action :set_menu_entry, only: [ :update, :destroy ]

  def index
    render json: @menu.menu_entries.includes(:menu_item), each_serializer: MenuEntrySerializer
  end

  def create
    menu_item = MenuItem.find_or_create_by(name: menu_item_params[:name])

    if menu_item.persisted?
      menu_entry = @menu.menu_entries.new(menu_item: menu_item, price_in_dollars: menu_item_params[:price])

      if menu_entry.save
        render json: menu_entry, serializer: MenuEntrySerializer, status: :created
      else
        render json: menu_entry.errors.full_messages, status: :unprocessable_entity
      end
    else
      render json: menu_item.errors.full_messages, status: :unprocessable_entity
    end
  end


  def update
    if @menu_entry.update(price_in_dollars: menu_entry_params[:price])
      render json: @menu_entry, serializer: MenuEntrySerializer
    else
      render json: @menu_entry.errors.full_messages, status: :unprocessable_entity
    end
  end

  def destroy
    @menu_entry.destroy
  end

  private

  def set_menu
    @menu = Menu.find(params[:menu_id])
  end

  def set_menu_entry
    @menu_entry = MenuEntry.find(params[:id])
  end

  def menu_item_params
    params.require(:menu_item).permit(:name, :price)
  end

  def menu_entry_params
    params.require(:menu_entry).permit(:price)
  end
end
