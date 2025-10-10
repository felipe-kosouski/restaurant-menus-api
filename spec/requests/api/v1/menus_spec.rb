require 'rails_helper'

RSpec.describe "Api::V1::Menus", type: :request do
  let!(:restaurant) { create(:restaurant) }
  let!(:menus) { create_list(:menu, 10, restaurant: restaurant) }
  let(:restaurant_id) { restaurant.id }
  let(:menu_id) { menus.first.id }

  describe "GET /api/v1/restaurants/:restaurant_id/menus" do
    before { get "/api/v1/restaurants/#{restaurant_id}/menus" }

    it "returns menus" do
      expect(json_response).not_to be_empty
      expect(json_response.size).to eq(10)
    end

    it "returns status code 200" do
      expect(response).to have_http_status(200)
    end

    context 'when there are menu items' do
      let!(:menu_with_items) { create(:menu, restaurant: restaurant) }
      let!(:menu_items) do
        create_list(:menu_item, 5).tap do |items|
          items.each { |item| create(:menu_entry, menu: menu_with_items, menu_item: item) }
        end
      end

      before { get "/api/v1/restaurants/#{restaurant_id}/menus" }

      it 'includes menu entries in the response' do
        menu = json_response.find { |m| m['id'] == menu_with_items.id }
        expect(menu).not_to be_nil
        expect(menu['menu_entries'].size).to eq(5)
      end

      it 'returns menu item details through menu entries' do
        menu = json_response.find { |m| m['id'] == menu_with_items.id }
        entry = menu['menu_entries'].first
        expect(entry).to have_key('menu_item')
        expect(entry['menu_item']).to have_key('name')
      end
    end
  end

  describe "GET /api/v1/restaurants/:restaurant_id/menus/:id" do
    before { get "/api/v1/restaurants/#{restaurant_id}/menus/#{menu_id}" }

    context "when the record exists" do
      it "returns the menu" do
        expect(json_response).not_to be_empty
        expect(json_response['id']).to eq(menu_id)
      end

      it "returns status code 200" do
        expect(response).to have_http_status(200)
      end

      context 'when the menu has items' do
        let!(:menu_with_items) { create(:menu, restaurant: restaurant) }
        let!(:menu_items) do
          create_list(:menu_item, 3).tap do |items|
            items.each { |item| create(:menu_entry, menu: menu_with_items, menu_item: item) }
          end
        end
        let(:menu_id) { menu_with_items.id }

        before { get "/api/v1/restaurants/#{restaurant_id}/menus/#{menu_id}" }

        it 'includes menu entries in the response' do
          expect(json_response['menu_entries'].size).to eq(3)
        end

        it 'returns menu item details through menu entries' do
          entry = json_response['menu_entries'].first
          expect(entry).to have_key('menu_item')
          expect(entry['menu_item']).to have_key('name')
        end
      end
    end

    context "when the record does not exist" do
      let(:menu_id) { 999 }

      it "returns status code 404" do
        expect(response).to have_http_status(404)
      end

      it "returns a not found message" do
        expect(response.body).to match(/Couldn't find Menu/)
      end
    end
  end

  describe "POST /api/v1/restaurants/:restaurant_id/menus" do
    let(:valid_attributes) { { name: 'Dinner Menu' } }

    context "when the request is valid" do
      before { post "/api/v1/restaurants/#{restaurant_id}/menus", params: { menu: valid_attributes } }

      it "creates a menu" do
        expect(json_response['name']).to eq('Dinner Menu')
      end

      it "returns status code 201" do
        expect(response).to have_http_status(201)
      end
    end

    context "when the request is invalid" do
      before { post "/api/v1/restaurants/#{restaurant_id}/menus", params: { menu: { name: nil } } }

      it "returns status code 422" do
        expect(response).to have_http_status(422)
      end

      it "returns a validation failure message" do
        expect(response.body).to match(/can't be blank/)
      end
    end
  end

  describe "PUT /api/v1/restaurants/:restaurant_id/menus/:id" do
    let(:valid_attributes) { { menu: { name: 'Updated Menu' } } }

    context "when the record exists" do
      before { put "/api/v1/restaurants/#{restaurant_id}/menus/#{menu_id}", params: valid_attributes }

      it "updates the record" do
        expect(json_response['name']).to eq('Updated Menu')
      end

      it "returns status code 200" do
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "DELETE /api/v1/restaurants/:restaurant_id/menus/:id" do
    before { delete "/api/v1/restaurants/#{restaurant_id}/menus/#{menu_id}" }

    it "returns status code 204" do
      expect(response).to have_http_status(204)
    end
  end
end
