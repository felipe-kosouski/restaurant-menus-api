class Api::V1::MenuItemsController < ApplicationController
  before_action :set_menu, only: [ :index, :create, :destroy ]
  before_action :set_menu_item, only: [ :show, :update, :destroy ]
  def index
    @menu_items = @menu.menu_items
    render json: @menu_items
  end

  def create
    @menu_item = @menu.menu_items.new(menu_item_params)
    if @menu_item.save
      render json: @menu_item, status: :created
    else
      render json: @menu_item.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @menu_item.destroy
  end

  private

  def set_menu
    @menu = Menu.find(params[:menu_id])
  end

  def set_menu_item
    @menu_item = @menu.menu_items.find(params[:id])
  end

  def menu_item_params
    params.require(:menu_item).permit(:name, :price)
  end
end
