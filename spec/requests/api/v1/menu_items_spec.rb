require 'rails_helper'

RSpec.describe "Api::V1::MenuItems", type: :request do
  let!(:restaurant) { create(:restaurant) }
  let!(:menu) { create(:menu, restaurant: restaurant) }
  let!(:menu_item) { create(:menu_item, name: "Classic Burguer") }
  let!(:menu_entry) { create(:menu_entry, menu: menu, menu_item: menu_item, price_in_dollars: 12.99) }

  describe 'GET /api/v1/menus/:menu_id/menu_items' do
    let!(:new_menu_item) { create(:menu_item, name: "Fries") }
    let!(:new_menu_entry) { create(:menu_entry, menu: menu, menu_item: new_menu_item, price_in_dollars: 4.99) }

    before { get "/api/v1/menus/#{menu.id}/menu_items" }

    it 'returns a successful response' do
      expect(response).to have_http_status(:ok)
    end

    it 'returns all menu entries for the specified menu' do
      expect(json_response.size).to eq(2)
    end

    it 'return the correct data structure' do
      expect(json_response[0]['price']).to eq(12.99)
      expect(json_response[0]['menu_item']['name']).to eq("Classic Burguer")
    end
  end

  describe 'POST /api/v1/menus/:menu_id/menu_items' do
    let(:valid_attributes) { { menu_item: { name: 'Pasta', price: 15.99 } } }

    context 'when the request is valid' do
      before { post "/api/v1/menus/#{menu.id}/menu_items", params: valid_attributes }

      it 'creates a menu entry' do
        expect(response).to have_http_status(:created)
      end

      it 'returns the created menu entry' do
        expect(json_response['price']).to eq(15.99)
        expect(json_response['menu_item']['name']).to eq('Pasta')
      end

      it 'stores price in cents' do
        menu_entry = MenuEntry.last
        expect(menu_entry.price).to eq(1599)
      end
    end

    context 'when menu item already exists' do
      let!(:existing_item) { create(:menu_item, name: 'Pizza') }
      let(:attributes) { { menu_item: { name: 'Pizza', price: 18.50 } } }

      before { post "/api/v1/menus/#{menu.id}/menu_items", params: attributes }

      it 'reuses the existing menu item' do
        expect(MenuItem.where(name: 'Pizza').count).to eq(1)
      end

      it 'creates a new menu entry with the price' do
        expect(response).to have_http_status(:created)
        expect(json_response['price']).to eq(18.50)
      end
    end

    context 'when the request is invalid' do
      let(:invalid_attributes) { { menu_item: { name: '', price: 10.00 } } }

      before { post "/api/v1/menus/#{menu.id}/menu_items", params: invalid_attributes }

      it 'returns status code 422' do
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'returns validation error messages' do
        expect(json_response).to include("Name can't be blank")
      end
    end

    context 'when price is zero or negative' do
      let(:invalid_price) { { menu_item: { name: 'Invalid Item', price: 0 } } }

      before { post "/api/v1/menus/#{menu.id}/menu_items", params: invalid_price }

      it 'returns status code 422' do
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'PUT /api/v1/menu_entries/:id' do
    let(:valid_attributes) { { menu_entry: { price: 14.99 } } }

    context 'when the record exists' do
      before { put "/api/v1/menu_entries/#{menu_entry.id}", params: valid_attributes }

      it 'updates the menu entry price' do
        expect(response).to have_http_status(:ok)
      end

      it 'returns the updated menu entry' do
        expect(json_response['price']).to eq(14.99)
      end

      it 'stores updated price in cents' do
        menu_entry.reload
        expect(menu_entry.price).to eq(1499)
      end
    end

    context 'when the price is invalid' do
      let(:invalid_attributes) { { menu_entry: { price: -5.00 } } }

      before { put "/api/v1/menu_entries/#{menu_entry.id}", params: invalid_attributes }

      it 'returns status code 422' do
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'returns validation error messages' do
        expect(json_response).to include("Price must be greater than 0")
      end
    end

    context 'when the record does not exist' do
      before { put "/api/v1/menu_entries/999", params: valid_attributes }

      it 'returns status code 404' do
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe 'DELETE /api/v1/menu_entries/:id' do
    context 'when the record exists' do
      before { delete "/api/v1/menu_entries/#{menu_entry.id}" }

      it 'returns status code 204' do
        expect(response).to have_http_status(:no_content)
      end

      it 'deletes the menu entry' do
        expect(MenuEntry.exists?(menu_entry.id)).to be_falsey
      end
    end

    context 'when the record does not exist' do
      before { delete "/api/v1/menu_entries/999" }

      it 'returns status code 404' do
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
