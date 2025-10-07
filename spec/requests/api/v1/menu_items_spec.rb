require 'rails_helper'

RSpec.describe "Api::V1::MenuItems", type: :request do
  let!(:menu) { create(:menu) }
  let!(:menu_items) { create_list(:menu_item, 10, menu: menu) }
  let(:menu_id) { menu.id }
  let(:menu_item_id) { menu_items.first.id }

  describe 'GET /api/v1/menus/:menu_id/menu_items' do
    before { get "/api/v1/menus/#{menu_id}/menu_items" }

    context 'when menu exists' do
      it 'returns menu items' do
        expect(json_response).not_to be_empty
        expect(json_response.size).to eq(10)
      end

      it 'returns status code 200' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when menu does not exist' do
      let(:menu_id) { 999 }

      it 'returns status code 404' do
        expect(response).to have_http_status(404)
      end

      it 'returns a not found message' do
        expect(response.body).to match(/Couldn't find Menu/)
      end
    end
  end

  describe 'GET /api/v1/menus/:menu_id/menu_items/:id' do
    before { get "/api/v1/menus/#{menu_id}/menu_items/#{menu_item_id}" }

    context 'when menu item exists' do
      it 'returns the menu item' do
        expect(json_response).not_to be_empty
        expect(json_response['id']).to eq(menu_item_id)
      end

      it 'returns status code 200' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when menu item does not exist' do
      let(:menu_item_id) { 999 }

      it 'returns status code 404' do
        expect(response).to have_http_status(404)
      end

      it 'returns a not found message' do
        expect(response.body).to match(/Couldn't find MenuItem/)
      end
    end
  end

  describe 'POST /api/v1/menus/:menu_id/menu_items' do
    let(:valid_attributes) { { menu_item: { name: 'Burguer', price: 12.5 } } }

    context 'when the request is valid' do
      before { post "/api/v1/menus/#{menu_id}/menu_items", params: valid_attributes }

      it 'creates a menu item' do
        expect(json_response['name']).to eq('Burguer')
        expect(json_response['price']).to eq('12.5')
      end

      it 'returns status code 201' do
        expect(response).to have_http_status(201)
      end
    end

    context 'when the request is invalid' do
      before { post "/api/v1/menus/#{menu_id}/menu_items", params: { menu_item: { name: nil } } }

      it 'returns status code 422' do
        expect(response).to have_http_status(422)
      end

      it 'returns a validation failure message' do
        expect(response.body).to match(/can't be blank/)
      end
    end
  end

  describe 'PUT /api/v1/menus/:menu_id/menu_items/:id' do
    let(:valid_attributes) { { menu_item: { name: 'Margherita Pizza', price: 15.0 } } }

    context 'when the record exists' do
      before { put "/api/v1/menus/#{menu_id}/menu_items/#{menu_item_id}", params: valid_attributes }

      it 'updates the record' do
        expect(json_response['name']).to eq('Margherita Pizza')
        expect(json_response['price']).to eq('15.0')
      end

      it 'returns status code 200' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the record does not exist' do
      let(:menu_item_id) { 999 }
      before { put "/api/v1/menus/#{menu_id}/menu_items/#{menu_item_id}", params: valid_attributes }

      it 'returns status code 404' do
        expect(response).to have_http_status(404)
      end

      it 'returns a not found message' do
        expect(response.body).to match(/Couldn't find MenuItem/)
      end
    end
  end

  describe 'DELETE /api/v1/menus/:menu_id/menu_items/:id' do
    before { delete "/api/v1/menus/#{menu_id}/menu_items/#{menu_item_id}" }

    it 'returns status code 204' do
      expect(response).to have_http_status(204)
    end
  end
end
